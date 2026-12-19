import 'package:flutter/material.dart';

import 'browser_page.dart';
import 'main.dart' show pvBackground, pvCard, pvMuted, pvRed, pvYellow;

class SharedLinkPage extends StatelessWidget {
  final String sharedContent;

  const SharedLinkPage({super.key, required this.sharedContent});

  String? get sharedUrl {
    final match = RegExp(r'https?://[^\\s]+', caseSensitive: false)
        .firstMatch(sharedContent);
    final raw = match?.group(0);
    if (raw == null) return null;
    final cleaned = raw.replaceAll(RegExp(r'[),.\\]}]+$'), '');
    final uri = Uri.tryParse(cleaned);
    if (uri == null || !uri.hasAuthority ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      return null;
    }
    return uri.toString();
  }

  @override
  Widget build(BuildContext context) {
    final url = sharedUrl;
    return Scaffold(
      backgroundColor: pvBackground,
      appBar: AppBar(
        backgroundColor: pvBackground,
        title: const Text('Shared with PLAYVEX',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: pvCard,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.link_rounded, color: pvYellow, size: 30),
            ),
            const SizedBox(height: 20),
            const Text('Link received',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            const Text(
              'PLAYVEX received content from another app. Check the link before opening it.',
              style: TextStyle(color: pvMuted, height: 1.5),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: pvCard,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SelectableText(
                sharedContent,
                style: const TextStyle(fontSize: 13, height: 1.45),
              ),
            ),
            const SizedBox(height: 20),
            if (url != null)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: pvRed,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BrowserPage(initialUrl: url),
                    ),
                  ),
                  icon: const Icon(Icons.open_in_browser_rounded),
                  label: const Text('Open in PLAYVEX Browser'),
                ),
              )
            else
              const Text(
                'No supported web link was found in this shared content.',
                style: TextStyle(color: pvMuted),
              ),
            const Spacer(),
            const Text(
              'Downloads are available only when the source provides an authorized way to save the media. PLAYVEX does not bypass DRM or access restrictions.',
              style: TextStyle(color: pvMuted, fontSize: 11, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}
