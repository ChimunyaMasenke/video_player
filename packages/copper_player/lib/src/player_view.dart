import 'package:flutter/material.dart';

import 'initialization.dart';
import 'native_player_view.dart';
import 'player_source.dart';
import 'webview/webview_backend.dart';
import 'webview/webview_flutter_backend.dart';

/// Reusable, source-agnostic media player.
///
/// Pass a remote URL or local file path and the player picks the right
/// backend:
///
/// * native `media_kit` playback for direct streams and local files, or
/// * an embedded WebView for embed/iframe pages.
///
/// Use [PlayerSourceType] to force a specific backend.
class CopperPlayer extends StatelessWidget {
  /// Remote stream URL or local media file path.
  final String source;

  /// Title shown in the app bar. When `null`, no title is shown.
  final String? title;

  /// Whether playback should start automatically.
  final bool autoPlay;

  /// Optional HTTP headers forwarded to the native player.
  final Map<String, String>? httpHeaders;

  /// How to interpret [source]. Defaults to [PlayerSourceType.auto].
  final PlayerSourceType sourceType;

  /// Accent colour for loaders/errors. Defaults to the theme primary.
  final Color? accentColor;

  /// Called by the player's close actions. When `null`, the native player
  /// falls back to [Navigator.maybePop].
  final VoidCallback? onClose;

  const CopperPlayer({
    super.key,
    required this.source,
    this.title,
    this.autoPlay = true,
    this.httpHeaders,
    this.sourceType = PlayerSourceType.auto,
    this.accentColor,
    this.onClose,
  });

  /// Initializes `media_kit`. Call once in `main()`.
  ///
  /// Safe to call multiple times.
  static void ensureInitialized() => ensureMediaKitInitialized();

  bool get _useWebView {
    switch (sourceType) {
      case PlayerSourceType.native:
        return false;
      case PlayerSourceType.webView:
        return true;
      case PlayerSourceType.auto:
        final isRemote =
            source.startsWith('http://') || source.startsWith('https://');
        // Local file paths are always handled by the native player.
        return isRemote && isWebStream(source);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_useWebView) {
      return NativePlayerView(
        source: source,
        title: title,
        autoPlay: autoPlay,
        httpHeaders: httpHeaders,
        accentColor: accentColor,
        onClose: onClose,
      );
    }

    return _buildWebView(context);
  }

  Widget _buildWebView(BuildContext context) {
    final request = WebViewRequest(
      url: source,
      title: title,
      accentColor: accentColor,
    );

    const fallback = WebViewFlutterBackend();
    final registered = WebViewBackendRegistry.registered;

    WebViewBackend? backend;
    if (registered != null && registered.supportsCurrentPlatform) {
      backend = registered;
    } else if (fallback.supportsCurrentPlatform) {
      backend = fallback;
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: title == null
            ? null
            : Text(
                title!,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: onClose == null
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: onClose,
              ),
      ),
      body: backend?.build(context, request) ?? _buildUnsupported(context),
    );
  }

  Widget _buildUnsupported(BuildContext context) {
    final accent = accentColor ?? Theme.of(context).colorScheme.primary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.public_off, size: 60, color: accent),
            const SizedBox(height: 20),
            const Text(
              "WebView playback isn't available on this platform.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add the copper_player_cef package and call '
              'registerCopperPlayerCef() to enable it on Windows/Linux.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
