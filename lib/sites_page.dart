import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'browser_page.dart';

const Color _bg = Color(0xFF09090D);
const Color _surface = Color(0xFF15151D);
const Color _card = Color(0xFF1D1D27);
const Color _red = Color(0xFFFF343D);
const Color _yellow = Color(0xFFFFD43B);
const Color _muted = Color(0xFF9A9AA8);

class SiteShortcut {
  final String id;
  final String name;
  final String url;
  final String group;
  final IconData icon;
  final Color tint;
  final bool custom;

  const SiteShortcut({
    required this.id,
    required this.name,
    required this.url,
    required this.group,
    required this.icon,
    required this.tint,
    this.custom = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'url': url,
        'group': group,
      };

  factory SiteShortcut.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] ?? 'Website').toString();
    final url = (json['url'] ?? '').toString();
    return SiteShortcut(
      id: (json['id'] ?? url).toString(),
      name: name,
      url: url,
      group: (json['group'] ?? 'My websites').toString(),
      icon: Icons.language_rounded,
      tint: const Color(0xFF6C83A5),
      custom: true,
    );
  }
}

const List<SiteShortcut> _builtInSites = [
  SiteShortcut(id: 'youtube', name: 'YouTube', url: 'https://www.youtube.com', group: 'Favorite', icon: Icons.smart_display_rounded, tint: Color(0xFFFF4242)),
  SiteShortcut(id: 'facebook', name: 'Facebook', url: 'https://www.facebook.com', group: 'Favorite', icon: Icons.facebook_rounded, tint: Color(0xFF5797F5)),
  SiteShortcut(id: 'instagram', name: 'Instagram', url: 'https://www.instagram.com', group: 'Favorite', icon: Icons.camera_alt_rounded, tint: Color(0xFFE66B9A)),
  SiteShortcut(id: 'google', name: 'Google', url: 'https://www.google.com', group: 'Favorite', icon: Icons.search_rounded, tint: Color(0xFF65A5F5)),
  SiteShortcut(id: 'tiktok', name: 'TikTok', url: 'https://www.tiktok.com', group: 'Favorite', icon: Icons.music_note_rounded, tint: Color(0xFF64D6D1)),
  SiteShortcut(id: 'vimeo', name: 'Vimeo', url: 'https://vimeo.com', group: 'Favorite', icon: Icons.play_circle_outline_rounded, tint: Color(0xFF61A9EF)),
  SiteShortcut(id: 'pinterest', name: 'Pinterest', url: 'https://www.pinterest.com', group: 'Favorite', icon: Icons.push_pin_rounded, tint: Color(0xFFE65A65)),
  SiteShortcut(id: 'whatsapp', name: 'WhatsApp', url: 'https://web.whatsapp.com', group: 'Favorite', icon: Icons.chat_rounded, tint: Color(0xFF42C77A)),
  SiteShortcut(id: 'ted', name: 'TED', url: 'https://www.ted.com', group: 'Entertainment', icon: Icons.lightbulb_outline_rounded, tint: Color(0xFFFF5555)),
  SiteShortcut(id: 'snapchat', name: 'Snapchat', url: 'https://www.snapchat.com', group: 'Entertainment', icon: Icons.camera_rounded, tint: Color(0xFFFFDF45)),
  SiteShortcut(id: 'snackvideo', name: 'SnackVideo', url: 'https://www.snackvideo.com', group: 'Entertainment', icon: Icons.movie_creation_outlined, tint: Color(0xFFFFB04D)),
  SiteShortcut(id: 'threads', name: 'Threads', url: 'https://www.threads.net', group: 'Entertainment', icon: Icons.alternate_email_rounded, tint: Color(0xFFE6E6E6)),
  SiteShortcut(id: 'wikipedia', name: 'Wikipedia', url: 'https://www.wikipedia.org', group: 'Learning', icon: Icons.menu_book_rounded, tint: Color(0xFFB9C2D0)),
  SiteShortcut(id: 'khanacademy', name: 'Khan Academy', url: 'https://www.khanacademy.org', group: 'Learning', icon: Icons.school_rounded, tint: Color(0xFF65C58B)),
  SiteShortcut(id: 'coursera', name: 'Coursera', url: 'https://www.coursera.org', group: 'Learning', icon: Icons.cast_for_education_rounded, tint: Color(0xFF6B9EEB)),
  SiteShortcut(id: 'bbc', name: 'BBC News', url: 'https://www.bbc.com/news', group: 'News', icon: Icons.newspaper_rounded, tint: Color(0xFFE45D5D)),
  SiteShortcut(id: 'reuters', name: 'Reuters', url: 'https://www.reuters.com', group: 'News', icon: Icons.public_rounded, tint: Color(0xFF75A5D8)),
  SiteShortcut(id: 'espn', name: 'ESPN', url: 'https://www.espn.com', group: 'Sports', icon: Icons.sports_soccer_rounded, tint: Color(0xFF62B98B)),
  SiteShortcut(id: 'olympics', name: 'Olympics', url: 'https://olympics.com', group: 'Sports', icon: Icons.emoji_events_rounded, tint: Color(0xFFFFC85B)),
  SiteShortcut(id: 'twitch', name: 'Twitch', url: 'https://www.twitch.tv', group: 'Gaming', icon: Icons.sports_esports_rounded, tint: Color(0xFFAA83F4)),
  SiteShortcut(id: 'steam', name: 'Steam', url: 'https://store.steampowered.com', group: 'Gaming', icon: Icons.videogame_asset_rounded, tint: Color(0xFF8EA8C7)),
  SiteShortcut(id: 'spotify', name: 'Spotify', url: 'https://open.spotify.com', group: 'Music', icon: Icons.headphones_rounded, tint: Color(0xFF55C878)),
  SiteShortcut(id: 'soundcloud', name: 'SoundCloud', url: 'https://soundcloud.com', group: 'Music', icon: Icons.graphic_eq_rounded, tint: Color(0xFFFFA04A)),
  SiteShortcut(id: 'applemusic', name: 'Apple Music', url: 'https://music.apple.com', group: 'Music', icon: Icons.music_note_rounded, tint: Color(0xFFE86D8E)),
  SiteShortcut(id: 'netflix', name: 'Netflix', url: 'https://www.netflix.com', group: 'Movies & Shows', icon: Icons.movie_rounded, tint: Color(0xFFE84C55)),
  SiteShortcut(id: 'plex', name: 'Plex', url: 'https://www.plex.tv', group: 'Movies & Shows', icon: Icons.live_tv_rounded, tint: Color(0xFFE6B84E)),
  SiteShortcut(id: 'pluto', name: 'Pluto TV', url: 'https://pluto.tv', group: 'Live TV', icon: Icons.tv_rounded, tint: Color(0xFF8F83E8)),
  SiteShortcut(id: 'youtube-live', name: 'YouTube Live', url: 'https://www.youtube.com/live', group: 'Live TV', icon: Icons.live_tv_rounded, tint: Color(0xFFFF5555)),
];

class SitesHubPage extends StatefulWidget {
  final String initialGroup;
  const SitesHubPage({super.key, this.initialGroup = 'All'});

  @override
  State<SitesHubPage> createState() => _SitesHubPageState();
}

class _SitesHubPageState extends State<SitesHubPage> {
  static const _favoritesKey = 'sites_hub_favorites_v1';
  static const _customSitesKey = 'sites_hub_custom_v1';
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _favoriteIds = {'youtube', 'facebook', 'instagram', 'google', 'tiktok'};
  final List<SiteShortcut> _customSites = [];
  String _query = '';
  String _selectedGroup = 'All';
  bool _loaded = false;

  final List<String> _groups = const [
    'All', 'Favorite', 'Entertainment', 'Movies & Shows',
    'Music', 'Live TV', 'Sports', 'News', 'Gaming', 'Learning', 'My websites',
  ];

  @override
  void initState() {
    super.initState();
    _selectedGroup = widget.initialGroup;
    _loadSavedSites();
  }

  Future<void> _loadSavedSites() async {
    final prefs = await SharedPreferences.getInstance();
    final savedFavorites = prefs.getStringList(_favoritesKey);
    final savedCustom = prefs.getString(_customSitesKey);
    if (!mounted) return;
    setState(() {
      if (savedFavorites != null) {
        _favoriteIds
          ..clear()
          ..addAll(savedFavorites);
      }
      if (savedCustom != null) {
        try {
          final decoded = jsonDecode(savedCustom) as List<dynamic>;
          _customSites
            ..clear()
            ..addAll(decoded.map((item) => SiteShortcut.fromJson(
                  Map<String, dynamic>.from(item as Map),
                )));
        } catch (_) {
          _customSites.clear();
        }
      }
      _loaded = true;
    });
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoritesKey, _favoriteIds.toList());
  }

  Future<void> _saveCustomSites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _customSitesKey,
      jsonEncode(_customSites.map((site) => site.toJson()).toList()),
    );
  }

  List<SiteShortcut> get _allSites => [..._builtInSites, ..._customSites];

  List<SiteShortcut> _sitesFor(String group) {
    final normalized = _query.trim().toLowerCase();
    return _allSites.where((site) {
      final matchesGroup = group == 'All' ||
          (group == 'Favorite'
              ? _favoriteIds.contains(site.id)
              : site.group == group);
      final matchesSearch = normalized.isEmpty ||
          site.name.toLowerCase().contains(normalized) ||
          site.url.toLowerCase().contains(normalized);
      return matchesGroup && matchesSearch;
    }).toList();
  }

  void _openSite(SiteShortcut site) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BrowserPage(initialUrl: site.url)),
    );
  }

  Future<void> _toggleFavorite(SiteShortcut site) async {
    setState(() {
      if (!_favoriteIds.add(site.id)) _favoriteIds.remove(site.id);
    });
    await _saveFavorites();
  }

  Future<void> _addWebsite() async {
    final nameController = TextEditingController();
    final urlController = TextEditingController();
    final result = await showDialog<SiteShortcut>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Add website'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Website name', hintText: 'Example: My website'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: urlController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(labelText: 'Website address', hintText: 'https://example.com'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final name = nameController.text.trim();
              var rawUrl = urlController.text.trim();
              if (name.isEmpty || rawUrl.isEmpty) return;
              if (!rawUrl.contains('://')) rawUrl = 'https://$rawUrl';
              final uri = Uri.tryParse(rawUrl);
              if (uri == null || !uri.hasAuthority ||
                  (uri.scheme != 'https' && uri.scheme != 'http')) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Enter a valid http or https website address.')),
                );
                return;
              }
              Navigator.pop(
                dialogContext,
                SiteShortcut(
                  id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
                  name: name,
                  url: uri.toString(),
                  group: 'My websites',
                  icon: Icons.language_rounded,
                  tint: const Color(0xFF6C83A5),
                  custom: true,
                ),
              );
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    nameController.dispose();
    urlController.dispose();
    if (result == null || !mounted) return;
    setState(() {
      _customSites.add(result);
      _favoriteIds.add(result.id);
    });
    await _saveCustomSites();
    await _saveFavorites();
  }

  Future<void> _removeCustomSite(SiteShortcut site) async {
    setState(() {
      _customSites.removeWhere((item) => item.id == site.id);
      _favoriteIds.remove(site.id);
    });
    await _saveCustomSites();
    await _saveFavorites();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        title: const Text('Sites', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          IconButton(
            tooltip: 'Add website',
            onPressed: _addWebsite,
            icon: const Icon(Icons.add_circle_outline_rounded, color: _yellow),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search websites...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                filled: true,
                fillColor: _surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 45,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _groups.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final group = _groups[index];
                final selected = _selectedGroup == group;
                return ChoiceChip(
                  label: Text(group),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedGroup = group),
                  selectedColor: _red.withValues(alpha: 0.22),
                  backgroundColor: _card,
                  side: BorderSide(color: selected ? _red : Colors.white10),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : _muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _selectedGroup == 'All' && _query.isEmpty
                ? _buildAllGroups()
                : _buildSiteGrid(_sitesFor(_selectedGroup)),
          ),
          if (!_loaded)
            const LinearProgressIndicator(minHeight: 2, color: _red),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addWebsite,
        backgroundColor: _red,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add site'),
      ),
    );
  }

  Widget _buildAllGroups() {
    final visibleGroups = _groups.where((group) =>
        group != 'All' && _sitesFor(group).isNotEmpty).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
      children: [
        for (final group in visibleGroups) ...[
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 12),
            child: Row(
              children: [
                Text(group, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                const Spacer(),
                if (group == 'My websites')
                  TextButton(onPressed: _addWebsite, child: const Text('Add')),
              ],
            ),
          ),
          _buildSiteGrid(_sitesFor(group)),
        ],
      ],
    );
  }

  Widget _buildSiteGrid(List<SiteShortcut> sites) {
    if (sites.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.travel_explore_rounded, size: 42, color: _muted),
              SizedBox(height: 12),
              Text('No websites found', style: TextStyle(fontWeight: FontWeight.w800)),
              SizedBox(height: 5),
              Text('Try another search or add a website.', textAlign: TextAlign.center, style: TextStyle(color: _muted, fontSize: 12)),
            ],
          ),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 12),
      itemCount: sites.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 16,
        crossAxisSpacing: 8,
        childAspectRatio: 0.83,
      ),
      itemBuilder: (context, index) {
        final site = sites[index];
        final favorite = _favoriteIds.contains(site.id);
        return InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _openSite(site),
          onLongPress: () => site.custom ? _removeCustomSite(site) : _toggleFavorite(site),
          child: Column(
            children: [
              Stack(
                children: [
                  Container(
                    width: 55,
                    height: 55,
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Icon(site.icon, color: site.tint, size: 28),
                  ),
                  if (favorite)
                    const Positioned(
                      right: 2,
                      top: 2,
                      child: Icon(Icons.star_rounded, size: 13, color: _yellow),
                    ),
                  if (site.custom)
                    const Positioned(
                      right: 2,
                      bottom: 2,
                      child: Icon(Icons.person_pin_circle_rounded, size: 13, color: _muted),
                    ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                site.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        );
      },
    );
  }
}
