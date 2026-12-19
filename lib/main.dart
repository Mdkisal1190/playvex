import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_sharing_intent/flutter_sharing_intent.dart';
import 'package:flutter_sharing_intent/model/sharing_file.dart';

import 'browser_page.dart';
import 'shared_link_page.dart';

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
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: Row(
              children: [
                const PlayvexLogo(size: 42, radius: 14),
                const SizedBox(width: 11),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('PLAYVEX', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                      ],
                    ),
                    const Text('PLAY MORE. DISCOVER MORE.', style: TextStyle(fontSize: 8, color: pvMuted, letterSpacing: 1.1)),
                  ],
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.notifications_none_rounded, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF38202B), Color(0xFF211B2B), Color(0xFF171722)],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('YOUR MEDIA,\nYOUR WAY.', style: TextStyle(fontSize: 28, height: 1.08, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  const Text('Discover, play and organize media in one place.', style: TextStyle(color: Color(0xFFC5C0C8), fontSize: 13)),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BrowserPage())),
                    style: FilledButton.styleFrom(backgroundColor: pvRed, foregroundColor: Colors.white),
                    icon: const Icon(Icons.explore_rounded, size: 18),
                    label: const Text('Open browser'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SectionHeading(title: 'Explore categories', action: 'See all')),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 104,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              children: const [
                CategoryTile(icon: Icons.movie_rounded, title: 'Movies', color: Color(0xFFFF565F)),
                CategoryTile(icon: Icons.music_note_rounded, title: 'Music', color: Color(0xFFFFC83D)),
                CategoryTile(icon: Icons.live_tv_rounded, title: 'Live TV', color: Color(0xFF8C72FF)),
                CategoryTile(icon: Icons.video_library_rounded, title: 'Videos', color: Color(0xFF39BDA5)),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SectionHeading(title: 'Featured for you', action: 'View all')),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 188,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              children: const [
                FeaturedCard(title: 'The Big Journey', subtitle: 'Featured collection', icon: Icons.landscape_rounded, tint: Color(0xFF62465E)),
                FeaturedCard(title: 'Sound Waves', subtitle: 'Music collection', icon: Icons.graphic_eq_rounded, tint: Color(0xFF4C536D)),
                FeaturedCard(title: 'Daily Discoveries', subtitle: 'New picks', icon: Icons.auto_awesome_rounded, tint: Color(0xFF655A37)),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 22)),
      ],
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
          subtitle: Text('Sign in and cloud sync will be added in a future milestone.'),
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
