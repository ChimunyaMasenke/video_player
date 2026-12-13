import 'package:copper_player/copper_player.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeBackend implements WebViewBackend {
  @override
  bool get supportsCurrentPlatform => true;

  @override
  Widget build(BuildContext context, WebViewRequest request) =>
      Text('fake webview: ${request.url}');
}

void main() {
  tearDown(WebViewBackendRegistry.unregister);

  testWidgets('forced webView uses the registered backend', (tester) async {
    WebViewBackendRegistry.register(_FakeBackend());

    await tester.pumpWidget(
      const MaterialApp(
        home: CopperPlayer(
          source: 'https://vidsrc.me/embed/movie?tmdb=1',
          sourceType: PlayerSourceType.webView,
        ),
      ),
    );

    expect(
      find.text('fake webview: https://vidsrc.me/embed/movie?tmdb=1'),
      findsOneWidget,
    );
  });

  testWidgets('unsupported platform shows setup guidance', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    try {
      await tester.pumpWidget(
        const MaterialApp(
          home: CopperPlayer(
            source: 'https://vidsrc.me/embed/movie?tmdb=1',
            sourceType: PlayerSourceType.webView,
          ),
        ),
      );

      expect(find.textContaining("isn't available"), findsOneWidget);
      expect(find.textContaining('copper_player_cef'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
