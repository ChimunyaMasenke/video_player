/// Optional Windows/Linux WebView backend for `copper_player`.
library;

import 'package:copper_player/copper_player.dart';

import 'src/cef_webview_backend.dart';

export 'src/cef_webview_backend.dart' show CefWebViewBackend;

/// Registers the CEF backend for Windows and Linux.
///
/// Call once in `main()` on desktop builds:
///
/// ```dart
/// void main() {
///   registerCopperPlayerCef();
///   runApp(const MyApp());
/// }
/// ```
void registerCopperPlayerCef() {
  WebViewBackendRegistry.register(const CefWebViewBackend());
}
