# copper_player_cef

Optional **Windows/Linux** WebView backend for [`copper_player`](../copper_player),
backed by [`webview_cef`](https://pub.dev/packages/webview_cef) (CEF / Chromium).

Opt-in so mobile/macOS consumers of `copper_player` never pull the CEF toolchain.

## Install

```yaml
dependencies:
  copper_player_cef:
    path: ../video_player/packages/copper_player_cef
```

## Register

Call once in `main()` on desktop builds:

```dart
import 'package:copper_player_cef/copper_player_cef.dart';

void main() {
  registerCopperPlayerCef();
  runApp(const MyApp());
}
```

`CopperPlayer(source: url, sourceType: PlayerSourceType.webView)` will then use
CEF on Windows/Linux.

## Required host setup

CEF needs runner-level wiring (see the `webview_cef` docs):

- **Windows:** add `initCEFProcesses` and `handleWndProcForCEF` hooks to
  `windows/runner/main.cpp`; requires Windows 10+, C++20/MSVC and the Windows SDK.
  First build downloads ~330 MB of CEF.
- **Linux:** install the Flutter desktop toolchain
  (`clang`, `cmake`, `ninja-build`, `libgtk-3-dev`, `pkg-config`). CEF downloads
  on first build.
- **macOS:** only if you also use CEF on macOS — set `platform :osx, '12.0'`,
  add the Podfile `post_install` helper hook, and install `cmake` + `ninja`.
  On macOS, `copper_player` already uses `webview_flutter`, so you normally do
  **not** add this package to macOS-only builds.
