/// How [CopperPlayer] should interpret a source URL/path.
enum PlayerSourceType {
  /// Pick native vs WebView using [isWebStream] (plus local-path detection).
  auto,

  /// Force the native `media_kit` player.
  native,

  /// Force the WebView backend.
  webView,
}

/// Heuristic to decide whether a remote source must be rendered by a WebView
/// rather than the native media player.
///
/// Ported from the original COPPER STREAM app and made slightly more robust by
/// ignoring query strings when checking the file extension.
bool isWebStream(String url) {
  final lower = url.toLowerCase();

  // Embed pages / iframes that require JavaScript to play.
  if (lower.contains('vidsrc') ||
      lower.contains('2embed') ||
      lower.contains('embed') ||
      lower.contains('.html')) {
    return true;
  }

  // Strip query/fragment so `.mp4?token=...` is still treated as native.
  final path = Uri.tryParse(lower)?.path ?? lower;
  return !(path.endsWith('.mp4') ||
      path.endsWith('.m3u8') ||
      path.endsWith('.mkv'));
}
