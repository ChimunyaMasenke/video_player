import 'package:copper_player/copper_player.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isWebStream', () {
    test('flags embed pages and iframes', () {
      expect(isWebStream('https://vidsrc.me/embed/movie?tmdb=1'), isTrue);
      expect(isWebStream('https://2embed.org/abc'), isTrue);
      expect(isWebStream('https://example.com/watch/embed'), isTrue);
      expect(isWebStream('https://example.com/page.html'), isTrue);
    });

    test('treats direct media containers as native', () {
      expect(isWebStream('https://cdn.example.com/movie.mp4'), isFalse);
      expect(isWebStream('https://cdn.example.com/live.m3u8'), isFalse);
      expect(isWebStream('https://cdn.example.com/movie.mkv'), isFalse);
    });

    test('ignores query strings when checking the extension', () {
      expect(
        isWebStream('https://cdn.example.com/movie.mp4?token=abc123'),
        isFalse,
      );
      expect(
        isWebStream('https://cdn.example.com/live.m3u8?token=abc123'),
        isFalse,
      );
    });

    test('treats unknown remote paths as web', () {
      expect(isWebStream('https://example.com/watch/12345'), isTrue);
    });
  });
}
