import 'package:flutter/widgets.dart';

/// Everything a [WebViewBackend] needs to render a source.
class WebViewRequest {
  final String url;
  final String? title;
  final Color? accentColor;

  const WebViewRequest({required this.url, this.title, this.accentColor});
}

/// A pluggable embedded-WebView implementation.
///
/// The core package ships a `webview_flutter` backend for Android/iOS/macOS.
/// Optional packages (e.g. `copper_player_cef`) can register a backend for
/// other platforms.
abstract class WebViewBackend {
  /// Whether this backend can render on the current platform.
  bool get supportsCurrentPlatform;

  /// Build the embedded webview. The returned widget is placed inside a
  /// `Scaffold` owned by [CopperPlayer].
  Widget build(BuildContext context, WebViewRequest request);
}

/// Global registry for an optional [WebViewBackend].
class WebViewBackendRegistry {
  WebViewBackendRegistry._();

  static WebViewBackend? _registered;

  /// The backend registered by an optional package, if any.
  static WebViewBackend? get registered => _registered;

  /// Register a backend for platforms the core package cannot handle.
  static void register(WebViewBackend backend) {
    _registered = backend;
  }

  /// Remove the registered backend (mainly for tests).
  static void unregister() {
    _registered = null;
  }
}
