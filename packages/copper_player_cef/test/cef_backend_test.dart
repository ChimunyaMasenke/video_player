import 'dart:io';

import 'package:copper_player/copper_player.dart';
import 'package:copper_player_cef/copper_player_cef.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(WebViewBackendRegistry.unregister);

  test('registerCopperPlayerCef registers the CEF backend', () {
    registerCopperPlayerCef();

    expect(WebViewBackendRegistry.registered, isA<CefWebViewBackend>());
  });

  test('CEF backend supports only Windows/Linux', () {
    const backend = CefWebViewBackend();

    expect(
      backend.supportsCurrentPlatform,
      Platform.isWindows || Platform.isLinux,
    );
  });
}
