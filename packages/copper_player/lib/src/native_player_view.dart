import 'dart:async';

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import 'initialization.dart';

/// Full-screen native video player backed by `media_kit` (libmpv).
///
/// Plays remote HTTP/HLS streams as well as local files (e.g. finished
/// downloads) on macOS, Windows, Linux, Android and iOS.
class NativePlayerView extends StatefulWidget {
  /// Remote stream URL or local media file path.
  final String source;

  /// Title shown in the app bar. When `null`, no title is shown.
  final String? title;

  /// Whether playback should start automatically.
  final bool autoPlay;

  /// Optional HTTP headers (e.g. Referer / User-Agent) forwarded to libmpv.
  final Map<String, String>? httpHeaders;

  /// Accent colour for the loader / error UI. Defaults to the theme primary.
  final Color? accentColor;

  /// Called by the error screen's "Go Back" action. Defaults to
  /// [Navigator.maybePop].
  final VoidCallback? onClose;

  const NativePlayerView({
    super.key,
    required this.source,
    this.title,
    this.autoPlay = true,
    this.httpHeaders,
    this.accentColor,
    this.onClose,
  });

  @override
  State<NativePlayerView> createState() => _NativePlayerViewState();
}

class _NativePlayerViewState extends State<NativePlayerView> {
  late final Player _player = Player();
  late final VideoController _controller = VideoController(_player);

  final List<StreamSubscription<dynamic>> _subscriptions = [];

  bool _isLoading = true;
  String? _errorMessage;

  Color get _accent =>
      widget.accentColor ?? Theme.of(context).colorScheme.primary;

  @override
  void initState() {
    super.initState();

    // Ensure libmpv is initialized before a Player is constructed.
    ensureMediaKitInitialized();

    // Surface libmpv errors (bad URL, unsupported codec, network failure...).
    _subscriptions.add(
      _player.stream.error.listen((message) {
        debugPrint('[CopperPlayer] Playback error: $message');
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _errorMessage = message;
        });
      }),
    );

    // Hide the loading indicator once playback has started.
    _subscriptions.add(
      _player.stream.buffering.listen((buffering) {
        if (!mounted || _errorMessage != null) return;
        if (!buffering && _isLoading) {
          setState(() => _isLoading = false);
        }
      }),
    );

    _open(widget.source);
  }

  /// Opens a remote stream URL (HTTP/HLS) or local downloaded file path.
  Future<void> openMedia(
    String source, {
    bool? autoPlay,
    Map<String, String>? httpHeaders,
  }) async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _player.open(
        Media(source, httpHeaders: httpHeaders ?? widget.httpHeaders),
        play: autoPlay ?? widget.autoPlay,
      );
      // Local files do not always emit a buffering event, so clear the
      // loader as soon as the media has been opened.
      if (mounted && _errorMessage == null) {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint('[CopperPlayer] Failed to open "$source": $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _open(String source) => openMedia(source);

  void _close() {
    final onClose = widget.onClose;
    if (onClose != null) {
      onClose();
    } else {
      Navigator.maybePop(context);
    }
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: widget.title == null
            ? null
            : Text(
                widget.title!,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_errorMessage != null) return _buildError();

    return Stack(
      fit: StackFit.expand,
      children: [
        Video(controller: _controller, fit: BoxFit.contain, fill: Colors.black),
        if (_isLoading)
          ColoredBox(
            color: Colors.black,
            child: Center(child: CircularProgressIndicator(color: _accent)),
          ),
      ],
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 60, color: _accent),
            const SizedBox(height: 20),
            const Text(
              'Unable to play this stream.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white54, fontSize: 13),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () => openMedia(widget.source),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _close,
              child: const Text(
                'Go Back',
                style: TextStyle(color: Colors.white54),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
