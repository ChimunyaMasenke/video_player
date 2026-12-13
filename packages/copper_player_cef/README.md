# copper_player_cef

Optional **Windows and Linux** WebView backend for
[`copper_player`](https://pub.dev/packages/copper_player), powered by
[`webview_cef`](https://pub.dev/packages/webview_cef) (CEF / Chromium).

`copper_player` already handles embedded WebView playback on Android, iOS, and
macOS through `webview_flutter`. This package fills the desktop gap:

| Platform | WebView backend |
|---|---|
| Android / iOS / macOS | built into `copper_player` |
| **Windows** | **this package (CEF)** |
| **Linux** | **this package (CEF)** |

It is a separate package on purpose: CEF pulls a large toolchain and a ~330 MB
download on first build. Apps that only target mobile/macOS should depend on
`copper_player` alone.

- **Repository:** <https://github.com/ChimunyaMasenke/video_player>
- **Changelog:** [CHANGELOG.md](CHANGELOG.md)
- **License:** [MIT](LICENSE)

## How it works

`copper_player_cef` implements `copper_player`'s `WebViewBackend` interface:

- `supportsCurrentPlatform` is true only on Windows and Linux.
- `build()` hosts a CEF view, initializes `WebviewManager` on first use, tracks
  the loading state, and disposes the controller when the widget is removed.

`registerCopperPlayerCef()` registers it in `WebViewBackendRegistry`. After
that, `CopperPlayer(source: url, sourceType: PlayerSourceType.webView)` (and
`PlayerSourceType.auto` for embed URLs) renders with CEF on Windows/Linux.

Because the backend only claims Windows and Linux, macOS and mobile keep using
the lighter built-in `webview_flutter` backend.

## Install

```yaml
dependencies:
  copper_player: ^0.1.0
  copper_player_cef: ^0.1.0
```

From the repository:

```yaml
dependencies:
  copper_player:
    git:
      url: https://github.com/ChimunyaMasenke/video_player.git
      path: packages/copper_player
      ref: v0.1.0
  copper_player_cef:
    git:
      url: https://github.com/ChimunyaMasenke/video_player.git
      path: packages/copper_player_cef
      ref: v0.1.0
```

## Register

Call once in `main()`, before `runApp`:

```dart
import 'package:copper_player/copper_player.dart';
import 'package:copper_player_cef/copper_player_cef.dart';

void main() {
  registerCopperPlayerCef();
  CopperPlayer.ensureInitialized();
  runApp(const MyApp());
}
```

Then play a WebView source normally:

```dart
CopperPlayer(
  source: 'https://vidsrc.me/embed/movie?tmdb=872585',
  sourceType: PlayerSourceType.webView,
)
```

Registration is global. `WebViewBackendRegistry.unregister()` removes it (mainly
useful in tests).

## Required host setup

CEF needs wiring at the runner level, beyond a normal Flutter plugin. Follow the
[`webview_cef` documentation](https://pub.dev/packages/webview_cef) for your
platform.

### Windows

- Requires Windows 10+, C++20/MSVC, and the Windows SDK.
- Add the CEF process and window-proc hooks (`initCEFProcesses`,
  `handleWndProcForCEF`) to `windows/runner/main.cpp`.
- The first build downloads roughly 330 MB of CEF and takes noticeably longer.

### Linux

Install the Flutter desktop toolchain:

```bash
sudo apt install clang cmake ninja-build libgtk-3-dev pkg-config
```

CEF downloads on the first build.

### macOS

You normally do **not** add this package to macOS-only builds, because
`copper_player` already uses `webview_flutter` there. If you deliberately want
CEF on macOS as well:

- set `platform :osx, '12.0'` in the Podfile,
- add the `webview_cef` `post_install` helper hook,
- install `cmake` and `ninja`.

> Adding `copper_player_cef` to an app that also builds macOS makes macOS builds
> pull CEF too, even though macOS uses `webview_flutter` at runtime.

## Limitations

- Windows and Linux only. Do not rely on it for Android, iOS, or macOS.
- Large first-build download and longer CI times.
- CEF embeds are heavier than `webview_flutter`; avoid it when a native stream
  will do.
- DRM-protected playback is not supported.

## License

[MIT](LICENSE) © 2026 Nchimunya Masenke.
