import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'webview_backend.dart';

/// Default WebView backend for Android, iOS and macOS.
class WebViewFlutterBackend implements WebViewBackend {
  const WebViewFlutterBackend();

  @override
  bool get supportsCurrentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return true;
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return false;
    }
  }

  @override
  Widget build(BuildContext context, WebViewRequest request) {
    return _WebViewFlutterBox(request: request);
  }
}

class _WebViewFlutterBox extends StatefulWidget {
  final WebViewRequest request;

  const _WebViewFlutterBox({required this.request});

  @override
  State<_WebViewFlutterBox> createState() => _WebViewFlutterBoxState();
}

class _WebViewFlutterBoxState extends State<_WebViewFlutterBox> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _isLoading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
          onWebResourceError: (error) {
            debugPrint('[CopperPlayer] WebView error: ${error.description}');
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.request.url));
  }

  @override
  Widget build(BuildContext context) {
    final accent =
        widget.request.accentColor ?? Theme.of(context).colorScheme.primary;

    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        if (_isLoading) Center(child: CircularProgressIndicator(color: accent)),
      ],
    );
  }
}
