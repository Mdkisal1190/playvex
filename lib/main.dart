import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_sharing_intent/flutter_sharing_intent.dart';
import 'package:flutter_sharing_intent/model/sharing_file.dart';

import 'browser_page.dart';
import 'shared_link_page.dart';
import 'sites_page.dart';

void main() {
  runApp(const PlayvexApp());
}

const Color pvBackground = Color(0xFF09090D);
const Color pvSurface = Color(0xFF15151D);
const Color pvCard = Color(0xFF1D1D27);
const Color pvRed = Color(0xFFFF343D);
const Color pvYellow = Color(0xFFFFD43B);
const Color pvMuted = Color(0xFF9A9AA8);

/// Matches the default PLAYVEX launcher icon: white rounded square with Flutter mark.
class PlayvexLogo extends StatelessWidget {
  final double size;
  final double radius;

  const PlayvexLogo({super.key, this.size = 42, this.radius = 14});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: FlutterLogo(size: size * 0.76),
    );
  }
}

class PlayvexApp extends StatelessWidget {
  const PlayvexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PLAYVEX',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: pvBackground,
        colorScheme: const ColorScheme.dark(
          primary: pvRed,
          secondary: pvYellow,
          surface: pvSurface,
        ),
        fontFamily: 'Roboto',
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selectedIndex = 0;
  StreamSubscription<List<SharedFile>>? _shareSubscription;

  @override
  void initState() {
    super.initState();
    _shareSubscription = FlutterSharingIntent.instance.sharedFiles.listen(
      _handleSharedFiles,
      onError: (Object error) => debugPrint('PLAYVEX share error: $error'),
    );
  }

  void _handleSharedFiles(List<SharedFile> files) {
    if (!mounted || files.isEmpty) return;
    final item = files.firstWhere(
      (file) => file.type == SharedMediaType.URL ||
          file.type == SharedMediaType.TEXT,
      orElse: () => files.first,
    );
    final content = (item.value ?? '').trim();
    if (content.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SharedLinkPage(sharedContent: content),
      ),
    );
  }

  @override
  void dispose() {
    _shareSubscription?.cancel();
    super.dispose();
  }
  final pages = const [
    HomePage(),
    ExplorePage(),
    DownloadsPage(),
    LibraryPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: selectedIndex, children: pages)),
      bottomNavigationBar: NavigationBar(
        height: 70,
        backgroundColor: const Color(0xFF111118),
        indicatorColor: pvRed.withValues(alpha: 0.16),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => setState(() => selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.explore_rounded), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.download_rounded), label: 'Downloads'),
          NavigationDestination(icon: Icon(Icons.bookmark_rounded), label: 'Library'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: Row(
              children: [
                const PlayvexLogo(size: 40, radius: 13),
                const SizedBox(width: 10),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('PLAYVEX', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
                    Text('PLAY MORE. DISCOVER MORE.', style: TextStyle(fontSize: 8, color: pvMuted, letterSpacing: 1.05)),
                  ],
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Sites',
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SitesHubPage())),
                  icon: const Icon(Icons.apps_rounded, color: pvYellow, size: 25),
                ),
                IconButton(
                  tooltip: 'Search',
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BrowserPage())),
                  icon: const Icon(Icons.search_rounded, color: Colors.white, size: 25),
                ),
                IconButton(
                  tooltip: 'Notifications',
                  onPressed: () {},
                  icon: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 23),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 2, 18, 14),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BrowserPage())),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
                decoration: BoxDecoration(color: pvSurface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
                child: const Row(
                  children: [
                    Icon(Icons.search_rounded, color: pvMuted),
                    SizedBox(width: 10),
                    Expanded(child: Text('Search videos, music and websites', style: TextStyle(color: pvMuted, fontSize: 13))),
                    Icon(Icons.mic_none_rounded, color: pvMuted, size: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 3, 18, 8),
            child: Container(
              height: 188,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(23),
                gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF632A3B), Color(0xFF30213D), Color(0xFF171722)]),
                border: Border.all(color: Colors.white12),
              ),
              child: Stack(
                children: [
                  Positioned(right: 12, top: 13, child: Icon(Icons.play_circle_fill_rounded, size: 112, color: Colors.white.withValues(alpha: 0.12))),
                  Positioned(left: 18, top: 17, child: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: pvYellow, borderRadius: BorderRadius.circular(20)), child: const Text('PLAYVEX PICKS', style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)))),
                  const Positioned(left: 18, bottom: 19, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Something great\\nto watch next.', style: TextStyle(fontSize: 25, height: 1.08, fontWeight: FontWeight.w900)),
                    SizedBox(height: 7),
                    Text('Discover videos, music and more', style: TextStyle(color: Colors.white70, fontSize: 11)),
                  ])),
                  Positioned(right: 17, bottom: 18, child: FilledButton(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BrowserPage())),
                    style: FilledButton.styleFrom(backgroundColor: pvRed, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9)),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.explore_rounded, size: 15), SizedBox(width: 5), Text('Explore', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))]),
                  )),
                ],
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SectionHeading(title: 'Browse categories', action: '')),
        SliverToBoxAdapter(
          child: SizedBox(height: 91, child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            scrollDirection: Axis.horizontal,
            children: const [
              CategoryTile(icon: Icons.movie_rounded, title: 'Movies', color: Color(0xFFFF565F)),
              CategoryTile(icon: Icons.music_note_rounded, title: 'Music', color: Color(0xFFFFC83D)),
              CategoryTile(icon: Icons.live_tv_rounded, title: 'Live TV', color: Color(0xFF8C72FF)),
              CategoryTile(icon: Icons.sports_esports_rounded, title: 'Gaming', color: Color(0xFF39BDA5)),
              CategoryTile(icon: Icons.play_circle_rounded, title: 'Videos', color: Color(0xFF5EA5FF)),
            ],
          )),
        ),
        const SliverToBoxAdapter(child: SectionHeading(title: 'Trending now', action: '')),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          sliver: SliverGrid(
            delegate: SliverChildListDelegate(const [
              HomeVideoCard(title: 'Explore the world', subtitle: 'Travel • Featured', icon: Icons.landscape_rounded, colors: [Color(0xFF345B65), Color(0xFF182A3A)], duration: '08:24'),
              HomeVideoCard(title: 'The sound of music', subtitle: 'Music • Mix', icon: Icons.graphic_eq_rounded, colors: [Color(0xFF70405D), Color(0xFF30223F)], duration: '12:06'),
              HomeVideoCard(title: 'Beyond the stars', subtitle: 'Science • Discovery', icon: Icons.auto_awesome_rounded, colors: [Color(0xFF3D477C), Color(0xFF20233E)], duration: '06:48'),
              HomeVideoCard(title: 'Game highlights', subtitle: 'Gaming • Spotlight', icon: Icons.sports_esports_rounded, colors: [Color(0xFF6A4D2E), Color(0xFF30251F)], duration: '10:15'),
            ]),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, mainAxisSpacing: 17, crossAxisSpacing: 12, childAspectRatio: 0.91,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SectionHeading(title: 'Keep discovering', action: '')),
        SliverToBoxAdapter(
          child: SizedBox(height: 142, child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            scrollDirection: Axis.horizontal,
            children: const [
              DiscoveryTile(title: 'Movie world', subtitle: 'Stories worth exploring', icon: Icons.local_movies_rounded, tint: Color(0xFF583A50)),
              DiscoveryTile(title: 'Audio zone', subtitle: 'Find your next soundtrack', icon: Icons.headphones_rounded, tint: Color(0xFF3D4C68)),
              DiscoveryTile(title: 'Live & more', subtitle: 'Explore live entertainment', icon: Icons.live_tv_rounded, tint: Color(0xFF4D5A3A)),
            ],
          )),
        ),
        const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.fromLTRB(18, 14, 18, 25), child: Center(child: Text('More discoveries coming to PLAYVEX', style: TextStyle(color: pvMuted, fontSize: 11))))),
      ],
    );
  }
}

class HomeVideoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final String duration;

  const HomeVideoCard({super.key, required this.title, required this.subtitle, required this.icon, required this.colors, required this.duration});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Container(
        width: double.infinity,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors)),
        child: Stack(children: [
          Center(child: Icon(icon, size: 57, color: Colors.white.withValues(alpha: 0.72))),
          Positioned(left: 9, top: 9, child: Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4), decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(7)), child: const Text('PLAYVEX', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 0.8)))),
          Positioned(right: 8, bottom: 8, child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4), decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(6)), child: Text(duration, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700)))),
          const Center(child: Icon(Icons.play_circle_outline_rounded, size: 31, color: Colors.white)),
        ]),
      )),
      const SizedBox(height: 8),
      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
      const SizedBox(height: 3),
      Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: pvMuted)),
    ]);
  }
}

class DiscoveryTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color tint;

  const DiscoveryTile({super.key, required this.title, required this.subtitle, required this.icon, required this.tint});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 235,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [tint, pvCard])),
      child: Row(children: [
        Icon(icon, size: 42, color: Colors.white70),
        const SizedBox(width: 12),
        Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          Text(subtitle, maxLines: 2, style: const TextStyle(fontSize: 10, color: Colors.white70)),
        ])),
      ]),
    );
  }
}

class SectionHeading extends StatelessWidget {
  final String title;
  final String action;
  const SectionHeading({super.key, required this.title, required this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 13),
      child: Row(
        children: [
          Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const Spacer(),
          Text(action, style: const TextStyle(fontSize: 11, color: pvYellow, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class CategoryTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  const CategoryTile({super.key, required this.icon, required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 82,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(color: pvCard, borderRadius: BorderRadius.circular(18)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 27),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class FeaturedCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color tint;
  const FeaturedCard({super.key, required this.title, required this.subtitle, required this.icon, required this.tint});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 230,
      margin: const EdgeInsets.only(right: 13),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [tint, const Color(0xFF20202A)]),
      ),
      child: Stack(
        children: [
          Positioned(right: 14, top: 15, child: Icon(icon, size: 72, color: Colors.white.withValues(alpha: 0.18))),
          Positioned(left: 16, bottom: 16, child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 10)),
              const SizedBox(height: 5),
              Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            ],
          )),
        ],
      ),
    );
  }
}

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Explore', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          const Text('Find something worth pressing play for.', style: TextStyle(color: pvMuted, fontSize: 12)),
          const SizedBox(height: 20),
          TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'Search movies, music and more',
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: pvSurface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 22),
          const Text('Browse', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          const Expanded(child: Center(child: Text('Your discoveries will appear here.', style: TextStyle(color: pvMuted)))),
        ],
      ),
    );
  }
}

class DownloadsPage extends StatelessWidget {
  const DownloadsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.download_for_offline_rounded,
      title: 'Your downloads',
      message: 'Authorized downloads will appear here. Download features are coming in a later milestone.',
    );
  }
}

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.bookmark_rounded,
      title: 'Your library',
      message: 'Save your favourite media and find it here.',
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
      children: [
        const Text('Profile', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        const Text('Your PLAYVEX account and app settings.', style: TextStyle(color: pvMuted, fontSize: 12)),
        const SizedBox(height: 24),
        const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: pvCard,
            child: Icon(Icons.account_circle_rounded, color: pvYellow),
          ),
          title: Text('Welcome to PLAYVEX'),
          subtitle: Text('You are browsing as a guest. Sign-in will be optional for cloud sync.'),
        ),
        const SizedBox(height: 12),
        const Divider(color: pvCard),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.info_outline_rounded, color: pvYellow),
          title: const Text('About PLAYVEX'),
          subtitle: const Text('App information and version'),
          trailing: const Icon(Icons.chevron_right_rounded, color: pvMuted),
          onTap: () {
            showAboutDialog(
              context: context,
              applicationName: 'PLAYVEX',
              applicationVersion: '0.2.0',
              applicationLegalese: 'PLAY MORE. DISCOVER MORE.',
            );
          },
        ),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  const EmptyState({super.key, required this.icon, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(color: pvCard, borderRadius: BorderRadius.circular(24)),
              child: Icon(icon, color: pvYellow, size: 36),
            ),
            const SizedBox(height: 18),
            Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: pvMuted, height: 1.5, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
