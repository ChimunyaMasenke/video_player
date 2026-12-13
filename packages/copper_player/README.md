# copper_player

Core reusable player: native `media_kit` playback plus WebView playback
(Android/iOS/macOS via `webview_flutter`).

## Install

```yaml
dependencies:
  copper_player:
    path: ../video_player/packages/copper_player
```

For Windows/Linux WebView embeds, also add `copper_player_cef` and call
`registerCopperPlayerCef()` in `main()`.

## Use

```dart
import 'package:copper_player/copper_player.dart';

void main() {
  CopperPlayer.ensureInitialized();
  runApp(const MyApp());
}

// Somewhere in a route:
CopperPlayer(
  source: 'https://example.com/movie.m3u8',
  title: 'My Movie',
  sourceType: PlayerSourceType.auto,
)
```

`PlayerSourceType.auto` uses a URL heuristic to pick native vs WebView. Pass
`PlayerSourceType.native` or `PlayerSourceType.webView` to force one.

## Local files

```dart
CopperPlayer(source: '/path/to/downloaded/movie.mp4', sourceType: PlayerSourceType.native)
```

## Customisation

- `accentColor` — overrides the default (`Theme.colorScheme.primary`) spinner/error colour.
- `onClose` — replaces the default `Navigator.maybePop` used by the error screen.
- `httpHeaders` — forwarded to libmpv.
