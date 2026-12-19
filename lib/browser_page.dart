import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'main.dart' show pvBackground, pvCard, pvMuted, pvRed, pvSurface, pvYellow;

class BrowserPage extends StatefulWidget {
  final String? initialUrl;

  const BrowserPage({super.key, this.initialUrl});

  @override
  State<BrowserPage> createState() => _BrowserPageState();
}

class _BrowserPageState extends State<BrowserPage> {
  late final WebViewController webController;
  final addressController = TextEditingController();
  int progress = 0;
  bool hasError = false;
  late String currentAddress;

  @override
  void initState() {
    super.initState();
    currentAddress = widget.initialUrl ?? 'https://www.google.com';
    addressController.text = currentAddress;
    webController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (value) => setState(() => progress = value),
          onPageStarted: (url) => setState(() {
            currentAddress = url;
            addressController.text = url;
            hasError = false;
          }),
          onPageFinished: (url) => setState(() {
            currentAddress = url;
            addressController.text = url;
            progress = 100;
          }),
          onWebResourceError: (_) => setState(() => hasError = true),
        ),
      )
      ..loadRequest(Uri.parse(currentAddress));
  }

  @override
  void dispose() {
    addressController.dispose();
    super.dispose();
  }

  void openAddress() {
    final raw = addressController.text.trim();
    if (raw.isEmpty) return;
    final looksLikeAddress = raw.contains('.') && !raw.contains(' ');
    final candidate = raw.contains('://') ? raw : 'https://$raw';
    final uri = looksLikeAddress ? Uri.tryParse(candidate) : Uri.https('www.google.com', '/search', {'q': raw});
    if (uri == null || !uri.hasAuthority ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid website address.')),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    webController.loadRequest(uri);
  }

  Future<void> goBack() async {
    if (await webController.canGoBack()) webController.goBack();
  }

  Future<void> goForward() async {
    if (await webController.canGoForward()) webController.goForward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pvBackground,
      appBar: AppBar(
        backgroundColor: pvBackground,
        titleSpacing: 18,
        title: const Text('PLAYVEX Browser', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Reload',
            onPressed: () => webController.reload(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
            child: Container(
              decoration: BoxDecoration(
                color: pvSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: Row(
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 13),
                    child: Icon(Icons.lock_outline_rounded, color: pvYellow, size: 18),
                  ),
                  Expanded(
                    child: TextField(
                      controller: addressController,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.go,
                      onSubmitted: (_) => openAddress(),
                      decoration: const InputDecoration(
                        hintText: 'Search or enter website',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: openAddress,
                    icon: const Icon(Icons.arrow_forward_rounded, color: pvRed),
                  ),
                ],
              ),
            ),
          ),
          if (progress < 100)
            LinearProgressIndicator(
              value: progress == 0 ? null : progress / 100,
              minHeight: 2,
              color: pvRed,
              backgroundColor: pvCard,
            ),
          Expanded(
            child: hasError
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.wifi_off_rounded, size: 42, color: pvMuted),
                          const SizedBox(height: 12),
                          const Text('This page could not be loaded', style: TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          const Text('Check your connection or try another address.', textAlign: TextAlign.center, style: TextStyle(color: pvMuted)),
                          const SizedBox(height: 14),
                          FilledButton(onPressed: () => webController.reload(), child: const Text('Try again')),
                        ],
                      ),
                    ),
                  )
                : WebViewWidget(controller: webController),
          ),
          Container(
            height: 58,
            decoration: const BoxDecoration(
              color: Color(0xFF111118),
              border: Border(top: BorderSide(color: Colors.white10)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(onPressed: goBack, icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19)),
                IconButton(onPressed: goForward, icon: const Icon(Icons.arrow_forward_ios_rounded, size: 19)),
                IconButton(onPressed: () => webController.loadRequest(Uri.parse('https://www.google.com')), icon: const Icon(Icons.home_rounded)),
                IconButton(onPressed: () => webController.reload(), icon: const Icon(Icons.refresh_rounded)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
