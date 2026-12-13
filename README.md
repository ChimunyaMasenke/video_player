# Copper Player

A standalone, reusable Flutter media player extracted from the **COPPER STREAM**
app (`~/Projects/streaming_app`).

It ships as two Dart packages:

| Package | Purpose |
|---|---|
| [`packages/copper_player`](packages/copper_player) | Core player: native playback via `media_kit` (libmpv) + WebView playback via `webview_flutter` (Android/iOS/macOS). |
| [`packages/copper_player_cef`](packages/copper_player_cef) | Optional Windows/Linux WebView backend backed by `webview_cef` (CEF). Opt-in. |

The core package is a **Dart package**, not a native plugin: it composes existing
plugins rather than wrapping hand-written platform code.

## Status

This is an in-progress migration. The original player code still lives in
`~/Projects/streaming_app` and has **not** been deleted. Nothing in the app has
been rewired yet, so both copies currently coexist on purpose.

## Run the example

```bash
cd example
flutter pub get
flutter run -d macos   # or android / ios
```

The example depends on the core package only, so macOS/desktop builds stay light
(no CEF toolchain). To exercise Windows/Linux WebView embeds, add
`copper_player_cef` to the example and call `registerCopperPlayerCef()`.

## Platform support

| Platform | Native (media_kit) | WebView embeds |
|---|:-:|:-:|
| Android | ✅ | ✅ (`webview_flutter`) |
| iOS | ✅ | ✅ (`webview_flutter`) |
| macOS | ✅ | ✅ (`webview_flutter`) |
| Windows | ✅ | ✅ with `copper_player_cef` |
| Linux | ✅ | ✅ with `copper_player_cef` |
| Web | ❌ | ❌ |

## Architecture

`CopperPlayer` routes a source to either the native player or a WebView backend.
WebView backends implement a small `WebViewBackend` interface and register
themselves in `WebViewBackendRegistry`. The core package registers
`webview_flutter` for Android/iOS/macOS; the optional CEF package registers a
Windows/Linux backend at app startup.

See the extraction plan for the full migration roadmap.
