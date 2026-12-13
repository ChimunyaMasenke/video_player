# copper_player

A reusable Flutter media player with **native** playback via
[`media_kit`](https://pub.dev/packages/media_kit) (libmpv) and **embedded
WebView** playback via
[`webview_flutter`](https://pub.dev/packages/webview_flutter).

One widget handles direct streams, local files, and JavaScript-dependent embed
pages:

```dart
CopperPlayer(
  source: 'https://example.com/movie.m3u8',
  title: 'My Movie',
)
```

`CopperPlayer` inspects the source and routes it to the right backend, or you can
force one with `PlayerSourceType`.

- **Repository:** <https://github.com/ChimunyaMasenke/video_player>
- **Changelog:** [CHANGELOG.md](CHANGELOG.md)
- **License:** [MIT](LICENSE)

## Features

- Automatic native vs. WebView routing from the source URL.
- Native playback of remote HTTP/HLS (`.m3u8`)/MKV streams and local files.
- In-app WebView playback for embed/iframe pages (`vidsrc`, `2embed`, ...).
- Optional HTTP headers forwarded to libmpv (`Referer`, `User-Agent`, ...).
- Loading overlay, error view with retry, and a configurable close callback.
- Theme-aware accent colour; no hard-coded branding.
- Extensible WebView backends through `WebViewBackendRegistry`
  (used by [`copper_player_cef`](https://pub.dev/packages/copper_player_cef)
  for Windows/Linux).
- Idempotent initialization: `CopperPlayer.ensureInitialized()`.

## Platform support

| Platform | Native (media_kit) | WebView embeds |
|---|:-:|:-:|
| Android | ✅ | ✅ built in |
| iOS | ✅ | ✅ built in |
| macOS | ✅ | ✅ built in |
| Windows | ✅ | add `copper_player_cef` |
| Linux | ✅ | add `copper_player_cef` |
| Web | ❌ | ❌ |

WebView playback on Windows/Linux requires the optional
[`copper_player_cef`](https://pub.dev/packages/copper_player_cef) package, which
registers a CEF-backed backend at runtime.

## Requirements

- Flutter **3.27** or newer
- Dart **3.11** or newer

## Install

```yaml
dependencies:
  copper_player: ^0.1.0
```

If you are working from the repository instead of pub.dev:

```yaml
dependencies:
  copper_player:
    git:
      url: https://github.com/ChimunyaMasenke/video_player.git
      path: packages/copper_player
      ref: v0.1.0
```

## Quick start

```dart
import 'package:copper_player/copper_player.dart';
import 'package:flutter/material.dart';

void main() {
  CopperPlayer.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: CopperPlayer(
        source: 'https://example.com/movie.m3u8',
        title: 'My Movie',
      ),
    );
  }
}
```

`ensureInitialized()` is safe to call multiple times, and the native player also
initializes lazily if it is missed.

## Usage

### Automatic routing

```dart
CopperPlayer(
  source: 'https://example.com/movie.m3u8',
  title: 'My Movie',
  // sourceType: PlayerSourceType.auto — the default
)
```

`auto` sends a **remote** source to a WebView when the URL looks like an embed
page. The heuristic (`isWebStream`) flags URLs containing `vidsrc`, `2embed`,
`embed`, or `.html`, and treats any remote path that does not end in `.mp4`,
`.m3u8`, or `.mkv` as a web page. Query strings are ignored, so
`movie.mp4?token=...` still plays natively. Local file paths always use the
native player.

### Force the native player

```dart
CopperPlayer(
  source: '/path/to/downloaded/movie.mkv',
  title: 'Downloaded movie',
  sourceType: PlayerSourceType.native,
)
```

### Force a WebView

```dart
CopperPlayer(
  source: 'https://vidsrc.me/embed/movie?tmdb=872585',
  sourceType: PlayerSourceType.webView,
)
```

### HTTP headers

```dart
CopperPlayer(
  source: 'https://cdn.example.com/movie.mp4',
  httpHeaders: const {
    'Referer': 'https://example.com/',
    'User-Agent': 'Mozilla/5.0',
  },
)
```

### Accent colour and close behaviour

```dart
CopperPlayer(
  source: url,
  accentColor: const Color(0xFFFFC107),
  onClose: () => Navigator.of(context).pop(),
)
```

Loaders and the error view default to `Theme.of(context).colorScheme.primary`.
The error view's close action defaults to `Navigator.maybePop`.

## API

`CopperPlayer` is a `StatelessWidget` with these fields:

| Field | Type | Default | Description |
|---|---|---|---|
| `source` | `String` | required | Remote URL or local file path. |
| `title` | `String?` | `null` | App bar title; hidden when null. |
| `autoPlay` | `bool` | `true` | Start playback immediately. |
| `httpHeaders` | `Map<String, String>?` | `null` | Forwarded to libmpv. |
| `sourceType` | `PlayerSourceType` | `auto` | `auto`, `native`, or `webView`. |
| `accentColor` | `Color?` | theme primary | Loader/error accent. |
| `onClose` | `VoidCallback?` | `Navigator.maybePop` | Close action. |

Static:

```dart
CopperPlayer.ensureInitialized(); // initializes media_kit once
```

Other exports:

- `PlayerSourceType` — enum: `auto`, `native`, `webView`.
- `isWebStream(String url)` — the routing heuristic, usable independently.
- `WebViewBackend`, `WebViewBackendRegistry`, `WebViewRequest` — the backend
  extension point.

## Architecture

- **`CopperPlayer`** (`src/player_view.dart`) owns the public API and decides
  between the native player and a WebView.
- **`NativePlayerView`** (`src/native_player_view.dart`) wraps `media_kit`'s
  `Player` + `VideoController`, subscribes to error/buffering streams, shows the
  loading and error UI, and supports retry.
- **Routing** (`src/player_source.dart`) holds `PlayerSourceType` and
  `isWebStream`.
- **WebView layer** (`src/webview/`) defines `WebViewRequest`, the
  `WebViewBackend` interface, the `WebViewBackendRegistry`, and the built-in
  `WebViewFlutterBackend` for Android/iOS/macOS.

Backend resolution for WebView sources:

1. A registered backend that supports the current platform.
2. The built-in `webview_flutter` backend (Android/iOS/macOS).
3. An on-screen message telling the host to add `copper_player_cef` and call
   `registerCopperPlayerCef()` (Windows/Linux).

### Custom WebView backend

```dart
import 'package:copper_player/copper_player.dart';

class MyBackend implements WebViewBackend {
  @override
  bool get supportsCurrentPlatform => /* platform check */ true;

  @override
  Widget build(BuildContext context, WebViewRequest request) {
    return MyEmbeddedWebView(url: request.url);
  }
}

void main() {
  WebViewBackendRegistry.register(MyBackend());
  CopperPlayer.ensureInitialized();
  runApp(const MyApp());
}
```

## Platform configuration

### Android

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

Add `android:usesCleartextTraffic="true"` to the `<application>` tag only if you
play plain `http://` streams.

### iOS

Deployment target **13.0**+. For plain HTTP, add an App Transport Security
exception (prefer per-domain `NSExceptionDomains` over
`NSAllowsArbitraryLoads`).

### macOS

Deployment target **12.0**+. Add the network client entitlement to both
`DebugProfile.entitlements` and `Release.entitlements`:

```xml
<key>com.apple.security.network.client</key>
<true/>
```

For local files, add user-selected or downloads read access (for example
`com.apple.security.files.downloads.read-write`).

### Windows / Linux

Native playback needs no extra configuration; `media_kit_libs_video` supplies
the libmpv binaries. WebView playback needs `copper_player_cef`.

## Limitations

- No Flutter web support.
- No DRM, PiP, casting, or subtitles UI.
- `auto` routing is URL-based; force a `sourceType` when the URL is ambiguous.

## License

[MIT](LICENSE) © 2026 Nchimunya Masenke.
