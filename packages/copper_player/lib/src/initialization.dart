import 'package:media_kit/media_kit.dart';

bool _initialized = false;

/// Idempotently initializes `media_kit` (libmpv).
///
/// Safe to call more than once. Host apps should call
/// [CopperPlayer.ensureInitialized] in `main()`; the native player also calls
/// this defensively before creating a `Player`.
void ensureMediaKitInitialized() {
  if (_initialized) return;
  MediaKit.ensureInitialized();
  _initialized = true;
}
