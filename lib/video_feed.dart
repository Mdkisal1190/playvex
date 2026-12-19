import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';

import 'browser_page.dart';
import 'main.dart' show pvBackground, pvCard, pvMuted, pvRed, pvSurface, pvYellow;

class NasaVideo {
  final String id;
  final String title;
  final String description;
  final String thumbnail;
  final String date;

  const NasaVideo({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnail,
    required this.date,
  });

  factory NasaVideo.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as List?)?.firstOrNull as Map? ?? {};
    final links = (json['links'] as List?) ?? const [];
    final preview = links.cast<Map>().where((link) => link['rel'] == 'preview').firstOrNull;
    return NasaVideo(
      id: (data['nasa_id'] ?? '').toString(),
      title: (data['title'] ?? 'NASA video').toString(),
      description: (data['description'] ?? '').toString(),
      thumbnail: (preview?['href'] ?? '').toString(),
      date: (data['date_created'] ?? '').toString(),
    );
  }
}

class LiveVideoFeed extends StatefulWidget {
  const LiveVideoFeed({super.key});

  @override
  State<LiveVideoFeed> createState() => _LiveVideoFeedState();
}

class _LiveVideoFeedState extends State<LiveVideoFeed> {
  static const _topics = <String, String>{
    'Space': 'space exploration',
    'Earth': 'Earth science',
    'Science': 'NASA science',
    'Missions': 'space mission',
  };

  String _selectedTopic = 'Space';
  late Future<List<NasaVideo>> _videos;

  @override
  void initState() {
    super.initState();
    _videos = _loadVideos(_topics[_selectedTopic]!);
  }

  Future<List<NasaVideo>> _loadVideos(String topic) async {
    final uri = Uri.https('images-api.nasa.gov', '/search', {
      'q': topic,
      'media_type': 'video',
      'page_size': '24',
    });
    final response = await http.get(uri).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('NASA video service returned ${response.statusCode}');
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final collection = decoded['collection'] as Map<String, dynamic>? ?? {};
    final items = collection['items'] as List? ?? const [];
    final seen = <String>{};
    return items
        .whereType<Map>()
        .map((item) => NasaVideo.fromJson(Map<String, dynamic>.from(item)))
        .where((video) =>
            video.id.isNotEmpty &&
            video.thumbnail.startsWith('https://') &&
            seen.add(video.id))
        .toList();
  }

  void _selectTopic(String topic) {
    setState(() {
      _selectedTopic = topic;
      _videos = _loadVideos(_topics[topic]!);
    });
  }

  void _openVideo(NasaVideo video) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => NasaVideoPlayerPage(video: video)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
          child: Row(
            children: [
              const Expanded(
                child: Text('Real videos', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B8A69).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('LIVE FEED', style: TextStyle(color: Color(0xFF75D6A6), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
              ),
              IconButton(
                tooltip: 'Refresh videos',
                onPressed: () => _selectTopic(_selectedTopic),
                icon: const Icon(Icons.refresh_rounded, size: 20, color: pvYellow),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 39,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            scrollDirection: Axis.horizontal,
            children: [
              for (final topic in _topics.keys)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(topic),
                    selected: _selectedTopic == topic,
                    onSelected: (_) => _selectTopic(topic),
                    selectedColor: pvRed.withValues(alpha: 0.22),
                    backgroundColor: pvCard,
                    side: BorderSide(color: _selectedTopic == topic ? pvRed : Colors.white10),
                    labelStyle: TextStyle(
                      color: _selectedTopic == topic ? Colors.white : pvMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<NasaVideo>>(
          future: _videos,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator(color: pvRed)),
              );
            }
            if (snapshot.hasError) {
              return _FeedMessage(
                icon: Icons.wifi_off_rounded,
                title: 'Videos could not load',
                message: 'Check your internet connection and try again.',
                action: 'Retry',
                onTap: () => _selectTopic(_selectedTopic),
              );
            }
            final videos = snapshot.data ?? const <NasaVideo>[];
            if (videos.isEmpty) {
              return const _FeedMessage(
                icon: Icons.video_library_outlined,
                title: 'No videos found',
                message: 'Try another topic or refresh the feed.',
              );
            }
            return GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: videos.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 12,
                childAspectRatio: 0.82,
              ),
              itemBuilder: (context, index) {
                final video = videos[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(15),
                  onTap: () => _openVideo(video),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: Image.network(
                                video.thumbnail,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: pvCard,
                                  child: const Icon(Icons.public_rounded, size: 45, color: pvMuted),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 8,
                              bottom: 8,
                              child: Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(20)),
                                child: const Icon(Icons.play_arrow_rounded, size: 19, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(video.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 3),
                      Text('NASA • ${video.date.length >= 4 ? video.date.substring(0, 4) : 'Video'}', maxLines: 1, style: const TextStyle(fontSize: 9, color: pvMuted)),
                    ],
                  ),
                );
              },
            );
          },
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(18, 8, 18, 4),
          child: Text('Source: NASA Image and Video Library. Video availability depends on the source.', style: TextStyle(color: pvMuted, fontSize: 9)),
        ),
      ],
    );
  }
}

class _FeedMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? action;
  final VoidCallback? onTap;

  const _FeedMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Center(
        child: Column(
          children: [
            Icon(icon, color: pvMuted, size: 36),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: pvMuted, fontSize: 11)),
            if (action != null) ...[
              const SizedBox(height: 12),
              TextButton(onPressed: onTap, child: Text(action!)),
            ],
          ],
        ),
      ),
    );
  }
}

class NasaVideoPlayerPage extends StatefulWidget {
  final NasaVideo video;

  const NasaVideoPlayerPage({super.key, required this.video});

  @override
  State<NasaVideoPlayerPage> createState() => _NasaVideoPlayerPageState();
}

class _NasaVideoPlayerPageState extends State<NasaVideoPlayerPage> {
  VideoPlayerController? _controller;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _prepareVideo();
  }

  Future<void> _prepareVideo() async {
    try {
      final response = await http
          .get(Uri.https('images-api.nasa.gov', '/asset/${widget.video.id}'))
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw Exception('Could not retrieve video file');
      }
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final collection = decoded['collection'] as Map<String, dynamic>? ?? {};
      final items = collection['items'] as List? ?? const [];
      final urls = items
          .whereType<Map>()
          .map((item) => (item['href'] ?? '').toString())
          .where((url) => url.startsWith('https://') && RegExp(r'\.mp4(?:\?|$)', caseSensitive: false).hasMatch(url))
          .toList();
      if (urls.isEmpty) throw Exception('No playable MP4 file is available for this item.');
      final controller = VideoPlayerController.networkUrl(Uri.parse(urls.first));
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _loading = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: pvBackground,
      appBar: AppBar(
        backgroundColor: pvBackground,
        title: const Text('PLAYVEX Player', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: controller?.value.isInitialized == true ? controller!.value.aspectRatio : 16 / 9,
            child: Container(
              color: Colors.black,
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: pvRed))
                  : _error != null
                      ? Center(child: Padding(padding: const EdgeInsets.all(20), child: Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70))))
                      : Stack(
                          alignment: Alignment.center,
                          children: [
                            VideoPlayer(controller!),
                            IconButton.filled(
                              onPressed: () => setState(() {
                                controller.value.isPlaying ? controller.pause() : controller.play();
                              }),
                              iconSize: 34,
                              icon: Icon(controller.value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                            ),
                          ],
                        ),
            ),
          ),
          if (controller?.value.isInitialized == true)
            VideoProgressIndicator(controller!, allowScrubbing: true, colors: const VideoProgressColors(playedColor: pvRed, bufferedColor: Colors.white38, backgroundColor: Colors.white12)),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.video.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                const Text('NASA public video library', style: TextStyle(color: pvYellow, fontSize: 11, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Text(
                  widget.video.description,
                  maxLines: 7,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: pvMuted, fontSize: 12, height: 1.45),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => BrowserPage(initialUrl: 'https://images.nasa.gov/details/${widget.video.id}'))),
                    icon: const Icon(Icons.open_in_browser_rounded),
                    label: const Text('Open NASA source in browser'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
