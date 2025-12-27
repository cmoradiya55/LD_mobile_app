import 'dart:async';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

class WebViewContainer extends StatefulWidget {
  final String initialUrl;
  final String title;

  const WebViewContainer({
    super.key,
    required this.initialUrl,
    required this.title,
  });

  @override
  State<WebViewContainer> createState() => _WebViewContainerState();

  // Helper method to get state from GlobalKey
  static Future<bool>? maybePopFromKey(
      GlobalKey<State<WebViewContainer>>? key) {
    if (key?.currentState != null &&
        key!.currentState is _WebViewContainerState) {
      return (key.currentState as _WebViewContainerState).maybePop();
    }
    return null;
  }
}

class _WebViewContainerState extends State<WebViewContainer> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _isLoading = true),
          onPageFinished: (_) => setState(() => _isLoading = false),
        ),
      )
      ..loadRequest(Uri.parse(widget.initialUrl));

    // Configure Android platform settings
    if (_controller.platform is AndroidWebViewController) {
      (_controller.platform as AndroidWebViewController)
        ..setMediaPlaybackRequiresUserGesture(false);
    }
  }

  /// Called by parent WillPopScope: returns true if app should pop.
  Future<bool> maybePop() async {
    if (await _controller.canGoBack()) {
      _controller.goBack();
      return false; // do not pop app
    }
    return true; // allow pop (exit)
  }

  @override
  Widget build(BuildContext context) {
    // Native-looking WebView - no AppBar, seamless integration
    return Stack(
      children: [
        // WebViewWidget(controller: _controller),
        if (_isLoading)
          const Center(
            child: CircularProgressIndicator(),
          ),
      ],
    );
  }
}
