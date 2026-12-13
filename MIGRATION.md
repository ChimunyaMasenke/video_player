# Migration status

**Started:** 2026-12-13
**Source app:** `/Users/nchimunyamasenke/Projects/streaming_app`
**Destination:** `/Users/nchimunyamasenke/Projects/video_player`

This is a **copy-first** migration. The original player code in `streaming_app`
has **not** been deleted or modified. Both copies intentionally coexist while the
new packages are validated.

## What was copied

| Original (`streaming_app`) | New location |
|---|---|
| `lib/screens/copper_media_player.dart` | `packages/copper_player/lib/src/native_player_view.dart` |
| `lib/screens/web_player_screen.dart` | `packages/copper_player/lib/src/webview/webview_flutter_backend.dart` |
| `video_player_screen.dart` → `_isWebStream()` | `packages/copper_player/lib/src/player_source.dart` |
| `main.dart` → `MediaKit.ensureInitialized()` | `CopperPlayer.ensureInitialized()` / `ensureMediaKitInitialized()` |

## Changes made while copying

- Renamed `CopperMediaPlayer` → `NativePlayerView`.
- Removed the hard-coded `'COPPER STREAM'` default title; `title` is now optional.
- Replaced hard-coded `Colors.amber` with `accentColor ?? Theme.colorScheme.primary`.
- Replaced `Navigator.pop` coupling with an optional `onClose` callback.
- Removed the hard-coded test-stream fallback; `source` is required.
- Added `CopperPlayer` facade with `PlayerSourceType.auto/native/webView`.
- Added a `WebViewBackend` interface + registry.
- Added the optional `copper_player_cef` package for Windows/Linux.

## Not done yet (deliberately)

- [ ] Rewire `streaming_app` to depend on these packages.
- [ ] Delete `lib/screens/copper_media_player.dart` and `web_player_screen.dart`.
- [ ] Remove player deps from the app's `pubspec.yaml`.
- [ ] Remove the external-browser path or adapt it to the package.
- [ ] Runtime test on real devices/desktop.
- [ ] Windows/Linux CEF runner setup + build test.
- [ ] Publish packages (or switch to git dependencies).
- [ ] `git init` this repo (currently not versioned).

## Validation so far

- `flutter pub get` — workspace root (core + cef + example share one lockfile) ✅
- `flutter analyze` — core (only Flutter 3.50 `material.dart` deprecation infos), cef (clean), example ✅
- `flutter test` — core (6 tests), cef (2 tests), example (1 test) ✅
- `dart format` — clean ✅
- `streaming_app` working tree — unchanged (`git status` clean) ✅

## Next safe step

Wire the app behind a feature flag or branch: add the package as a `path`
dependency, replace the two player call sites, keep the old files until the
runtime smoke tests pass, then delete the old files in a separate commit.
