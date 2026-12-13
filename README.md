# Copper Player

**A reusable Flutter media player for direct streams, local files, and embedded web players — on mobile and desktop.**

Copper Player wraps two very different playback worlds behind one widget:

- **Native playback** via [`media_kit`](https://pub.dev/packages/media_kit) (libmpv) for direct media: MP4, HLS (`.m3u8`), MKV, and local downloaded files.
- **Embedded WebView playback** via [`webview_flutter`](https://pub.dev/packages/webview_flutter) for JavaScript-dependent embed pages such as `vidsrc` and `2embed`.

A single `CopperPlayer` widget picks the right backend from the source URL, or you can force one. The core package has no hand-written native code — it composes existing plugins, so adding it as a dependency is all the host app needs to do.

## Features

- One widget: `CopperPlayer` routes native vs. WebView automatically.
- Native playback of remote HTTP/HLS/MKV streams and local files.
- In-app WebView playback of embed/iframe pages.
- Optional HTTP headers (`Referer`, `User-Agent`, ...) forwarded to libmpv.
- Buffering/loading overlays, an error view with retry, and a configurable close action.
- Themeable accent colour, no hard-coded branding.
- Pluggable WebView backends via a tiny registry.
- Optional Windows/Linux WebView support through a separate CEF package.
- Runs on Android, iOS, macOS, Windows, and Linux. (Web is not supported.)

## Packages

| Package | Description |
|---|---|
| [`packages/copper_player`](packages/copper_player) | Core player. Native playback everywhere plus WebView playback on Android, iOS, and macOS. This is the package most apps need. |
| [`packages/copper_player_cef`](packages/copper_player_cef) | Optional Windows/Linux WebView backend backed by [`webview_cef`](https://pub.dev/packages/webview_cef) (CEF/Chromium). Opt-in so other platforms never pull the CEF toolchain. |

Both are plain **Dart packages** (not plugin templates). The native engines and WebView implementations come from their transitive plugin dependencies.

## Platform support

| Platform | Native (media_kit) | WebView embeds |
|---|:-:|:-:|
| Android | ✅ | ✅ built in (`webview_flutter`) |
| iOS | ✅ | ✅ built in (`webview_flutter`) |
| macOS | ✅ | ✅ built in (`webview_flutter`) |
| Windows | ✅ | ✅ with `copper_player_cef` |
| Linux | ✅ | ✅ with `copper_player_cef` |
| Web | ❌ | ❌ |

> WebView support on Windows/Linux requires the optional CEF package and runner-level setup. See [Windows/Linux WebView](#windowslinux-webview-cef).

## Requirements

- Flutter **3.27** or newer
- Dart **3.11** or newer

## Installation

### From this repository (path dependency)

```yaml
dependencies:
  copper_player:
    path: ../video_player/packages/copper_player
```

### From Git

```yaml
dependencies:
  copper_player:
    git:
      url: https://github.com/ChimunyaMasenke/video_player.git
      path: packages/copper_player
      ref: v0.1.0
```

### From pub.dev (once published)

```yaml
dependencies:
  copper_player: ^0.1.0
```

## Quick start

Initialize the playback engine once, then show `CopperPlayer` wherever you want a video:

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
    return MaterialApp(
      home: CopperPlayer(
        source: 'https://example.com/movie.m3u8',
        title: 'My Movie',
      ),
    );
  }
}
```

`CopperPlayer.ensureInitialized()` is idempotent. It is safe to call more than once, and the native player also initializes lazily if a host forgets.

## Usage

### Automatic routing

```dart
CopperPlayer(
  source: 'https://example.com/movie.m3u8',
  title: 'My Movie',
  sourceType: PlayerSourceType.auto, // default
)
```

In `auto` mode a remote source is sent to a WebView when the URL looks like an embed page (`vidsrc`, `2embed`, `embed`, `.html`, or an unknown path), and to the native player otherwise. Local file paths always use the native player.

### Force the native player

Useful for local downloads and direct media URLs:

```dart
CopperPlayer(
  source: '/Users/me/Downloads/movie.mkv',
  title: 'Downloaded movie',
  sourceType: PlayerSourceType.native,
)
```

### Force a WebView

Useful when you know a URL is an embed page even if it doesn't match the heuristic:

```dart
CopperPlayer(
  source: 'https://vidsrc.me/embed/movie?tmdb=872585',
  title: 'Trailer',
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

### Accent colour

Loaders and the error view default to `Theme.of(context).colorScheme.primary`. Override it when embedding the player in a differently themed surface:

```dart
CopperPlayer(
  source: url,
  accentColor: const Color(0xFFFFC107),
)
```

### Custom close behaviour

The error view's close action defaults to `Navigator.maybePop`. Pass `onClose` to control it (for example, to close a modal or reset app state):

```dart
CopperPlayer(
  source: url,
  onClose: () => Navigator.of(context).pop(),
)
```

### Custom WebView backend

The core package routes WebView playback through a small interface. Optional packages register a backend at startup; a registered backend wins when it supports the current platform.

```dart
import 'package:copper_player/copper_player.dart';

class MyWebViewBackend implements WebViewBackend {
  @override
  bool get supportsCurrentPlatform => /* your platform check */ true;

  @override
  Widget build(BuildContext context, WebViewRequest request) {
    return MyEmbeddedWebView(url: request.url);
  }
}

void main() {
  WebViewBackendRegistry.register(MyWebViewBackend());
  CopperPlayer.ensureInitialized();
  runApp(const MyApp());
}
```

Backend resolution order:

1. A backend registered in `WebViewBackendRegistry` that reports `supportsCurrentPlatform`.
2. The built-in `webview_flutter` backend (Android, iOS, macOS).
3. A guidance panel telling the host app to add `copper_player_cef` on Windows/Linux.

## Architecture

```
                       ┌───────────────────────────┐
                       │        CopperPlayer       │
                       │  source + sourceType      │
                       └─────────────┬─────────────┘
                                     │ route
                    ┌────────────────┴─────────────────┐
                    │                                  │
          sourceType == native                 sourceType == webView
          or direct media URL                  or embed URL / forced
                    │                                  │
                    ▼                                  ▼
        ┌────────────────────┐          ┌───────────────────────────┐
        │  NativePlayerView  │          │   WebViewBackendRegistry  │
        │  media_kit/libmpv  │          └─────────────┬─────────────┘
        └────────────────────┘                        │
                                         registered backend?
                                        ┌─────────────┴─────────────┐
                                        │ yes                       │ no
                                        ▼                           ▼
                             ┌────────────────────┐      ┌──────────────────────┐
                             │ CefWebViewBackend  │      │ WebViewFlutterBackend│
                             │ (Win/Linux, opt-in)│      │ (Android/iOS/macOS)  │
                             └────────────────────┘      └──────────────────────┘
```

### `CopperPlayer` (facade)

`lib/src/player_view.dart` owns the public API and routing. It builds the app bar/chrome and either returns a `NativePlayerView` or a WebView-backed `Scaffold`.

### Source routing

`lib/src/player_source.dart` holds `PlayerSourceType` and `isWebStream()`. The heuristic:

```dart
bool isWebStream(String url) {
  final lower = url.toLowerCase();

  if (lower.contains('vidsrc') ||
      lower.contains('2embed') ||
      lower.contains('embed') ||
      lower.contains('.html')) {
    return true;
  }

  final path = Uri.tryParse(lower)?.path ?? lower;
  return !(path.endsWith('.mp4') ||
      path.endsWith('.m3u8') ||
      path.endsWith('.mkv'));
}
```

Query strings are ignored when checking the extension, so `movie.mp4?token=...` still plays natively.

### Native player

`lib/src/native_player_view.dart` wraps `media_kit`'s `Player` + `VideoController`. It:

- subscribes to the error and buffering streams,
- shows a loading overlay until playback starts or the file opens,
- exposes `openMedia(source, {autoPlay, httpHeaders})` for retry and external callers,
- renders an error view with **Try Again** and a configurable **Go Back**.

### WebView backends

`lib/src/webview/webview_backend.dart` defines:

- `WebViewRequest` — the URL, title, and accent colour a backend needs.
- `WebViewBackend` — `supportsCurrentPlatform` plus `build(context, request)`.
- `WebViewBackendRegistry` — a single optional registered backend.

The built-in `WebViewFlutterBackend` (`webview_flutter`) enables JavaScript, tracks page load progress for the spinner, and reports resource errors to the debug console.

### CEF backend (optional)

`packages/copper_player_cef` implements `WebViewBackend` with [`webview_cef`](https://pub.dev/packages/webview_cef) for Windows and Linux. `registerCopperPlayerCef()` installs it. It manages `WebviewManager` initialization, per-view creation, loading state, and disposal.

### Initialization

`lib/src/initialization.dart` wraps `MediaKit.ensureInitialized()` in an idempotent guard used by both `CopperPlayer.ensureInitialized()` and the native player's `initState`.

## Windows/Linux WebView (CEF)

Add the optional package:

```yaml
dependencies:
  copper_player_cef:
    path: ../video_player/packages/copper_player_cef
```

Register it before `runApp`:

```dart
import 'package:copper_player_cef/copper_player_cef.dart';

void main() {
  registerCopperPlayerCef();
  CopperPlayer.ensureInitialized();
  runApp(const MyApp());
}
```

### Host setup

- **Windows:** add `initCEFProcesses` and `handleWndProcForCEF` hooks to
  `windows/runner/main.cpp`. Requires Windows 10+, C++20/MSVC, and the Windows
  SDK. The first build downloads roughly 330 MB of CEF.
- **Linux:** install the Flutter desktop toolchain (`clang`, `cmake`,
  `ninja-build`, `libgtk-3-dev`, `pkg-config`). CEF downloads on the first build.
- **macOS:** normally not needed, because the core package already uses
  `webview_flutter` on macOS. If you deliberately use CEF on macOS too, set
  `platform :osx, '12.0'`, add the Podfile `post_install` helper hook, and
  install `cmake` + `ninja`.

> Adding `copper_player_cef` to an app that also builds macOS will make macOS
> builds pull CEF as well. If Windows/Linux WebView embeds are only a future
> target, depend on `copper_player` only for now.

## Platform configuration

### Android

`android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />

<application android:usesCleartextTraffic="true" ...>
```

`usesCleartextTraffic` is only needed for plain `http://` streams. Prefer HTTPS.

### iOS

- Deployment target **13.0** or newer.
- For plain `http://` sources, add an App Transport Security exception:

```xml
<key>NSAppTransportSecurity</key>
<dict>
  <key>NSAllowsArbitraryLoads</key>
  <true/>
</dict>
```

Prefer per-domain `NSExceptionDomains` over `NSAllowsArbitraryLoads`.

### macOS

- Deployment target **12.0** or newer.
- Network access in both `DebugProfile.entitlements` and `Release.entitlements`:

```xml
<key>com.apple.security.network.client</key>
<true/>
```

- For local files, the app also needs user-selected or downloads read access
  (for example `com.apple.security.files.downloads.read-write`).

### Windows / Linux (native playback)

No extra configuration: `media_kit_libs_video` ships the required libmpv binaries.

## Example app

A runnable demo lives in [`example/`](example). It lets you paste a URL and play it with auto routing, forced native playback, or forced WebView, plus a built-in vidsrc embed example.

```bash
cd example
flutter pub get
flutter run -d macos    # or android / ios
```

The example depends only on `copper_player`, so desktop/macOS builds stay light
(no CEF toolchain).

## Project layout

```
video_player/
├── pubspec.yaml                     # pub workspace root
├── packages/
│   ├── copper_player/               # core package
│   │   ├── lib/
│   │   │   ├── copper_player.dart   # public exports
│   │   │   └── src/
│   │   │       ├── player_view.dart             # CopperPlayer facade
│   │   │       ├── player_source.dart           # routing + isWebStream()
│   │   │       ├── native_player_view.dart      # media_kit player
│   │   │       ├── initialization.dart          # MediaKit init guard
│   │   │       └── webview/
│   │   │           ├── webview_backend.dart          # interface + registry
│   │   │           └── webview_flutter_backend.dart  # built-in backend
│   │   └── test/
│   └── copper_player_cef/           # optional Windows/Linux backend
│       ├── lib/
│       │   ├── copper_player_cef.dart
│       │   └── src/cef_webview_backend.dart
│       └── test/
└── example/                         # demo app
```

The repo is a [pub workspace](https://dart.dev/tools/pub/workspaces): one
`flutter pub get` at the root resolves all members into a shared `pubspec.lock`.

## Development

```bash
# Resolve the whole workspace once
flutter pub get

# Analyze and test each member
(cd packages/copper_player     && flutter analyze && flutter test)
(cd packages/copper_player_cef && flutter analyze && flutter test)
(cd example                    && flutter analyze && flutter test)

# Format
dart format packages/copper_player/lib packages/copper_player/test \
  packages/copper_player_cef/lib packages/copper_player_cef/test \
  example/lib example/test
```

Test suites currently cover:

- `copper_player`: `isWebStream` truth table and WebView backend routing/fallback (6 tests).
- `copper_player_cef`: backend registration and platform support (2 tests).
- `example`: widget smoke test (1 test).

## Publishing

Both packages are intended to be published to pub.dev, in order:

1. `copper_player` — the core package. Publish first.
2. `copper_player_cef` — replace its `path:` dependency with
   `copper_player: ^0.1.0` and remove `publish_to: none` before publishing.

Before a real publish:

```bash
cd packages/copper_player
dart pub publish --dry-run
```

Package versions are immutable once published; bump the version and update
`CHANGELOG.md` for every release.

## Limitations

- **No Flutter web support.** `media_kit` cannot play on web and neither backend
  target it.
- **DRM, PiP, casting, and subtitles UI** are not implemented.
- **CEF is heavy.** Windows/Linux WebView embeds add a large first-build download
  and extra runner configuration.
- The `auto` heuristic is URL-based; use `sourceType` when you know better.

## License

[MIT](LICENSE) © 2026 Nchimunya Masenke.

## Contributing

Issues and pull requests are welcome at
<https://github.com/ChimunyaMasenke/video_player>.
