import 'dart:io';

import 'package:copper_player/copper_player.dart';
import 'package:flutter/material.dart';
import 'package:webview_cef/webview_cef.dart';

/// WebView backend powered by CEF for Windows and Linux.
class CefWebViewBackend implements WebViewBackend {
  const CefWebViewBackend();

  @override
  bool get supportsCurrentPlatform => Platform.isWindows || Platform.isLinux;

  @override
  Widget build(BuildContext context, WebViewRequest request) {
    return _CefWebView(request: request);
  }
}

class _CefWebView extends StatefulWidget {
  final WebViewRequest request;

  const _CefWebView({required this.request});

  @override
  State<_CefWebView> createState() => _CefWebViewState();
}

class _CefWebViewState extends State<_CefWebView> {
  WebViewController? _controller;

  Color get _accent =>
      widget.request.accentColor ?? Theme.of(context).colorScheme.primary;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    await WebviewManager().initialize();
    if (!mounted) return;

    final controller = WebviewManager().createWebView(
      loading: Center(child: CircularProgressIndicator(color: _accent)),
    );

    controller.setWebviewListener(
      WebviewEventsListener(
        onLoadEnd: (controller, url) {
          debugPrint('[CopperPlayer] CEF loaded => $url');
        },
        onConsoleMessage: (level, message, source, line) {
          debugPrint('[CopperPlayer] CEF console: $message');
        },
      ),
    );

    setState(() => _controller = controller);
    await controller.initialize(widget.request.url);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    if (controller == null) {
      return Center(child: CircularProgressIndicator(color: _accent));
    }

    return ValueListenableBuilder<bool>(
      valueListenable: controller,
      builder: (context, ready, _) =>
          ready ? controller.webviewWidget : controller.loadingWidget,
    );
  }
}
