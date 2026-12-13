import 'package:copper_player/copper_player.dart';
import 'package:flutter/material.dart';

void main() {
  CopperPlayer.ensureInitialized();
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Copper Player Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFFC107),
          secondary: Color(0xFFFFC107),
        ),
      ),
      home: const DemoScreen(),
    );
  }
}

class DemoScreen extends StatefulWidget {
  const DemoScreen({super.key});

  @override
  State<DemoScreen> createState() => _DemoScreenState();
}

class _DemoScreenState extends State<DemoScreen> {
  static const String _testStream =
      'https://user-images.githubusercontent.com/28951144/229373695-22f88f13-d18f-4288-9bf1-c3e078d83722.mp4';
  static const String _testEmbed = 'https://vidsrc.me/embed/movie?tmdb=872585';

  final TextEditingController _sourceController = TextEditingController(
    text: _testStream,
  );

  @override
  void dispose() {
    _sourceController.dispose();
    super.dispose();
  }

  void _play(PlayerSourceType type, String source) {
    if (source.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CopperPlayer(
          source: source,
          title: 'Copper Player',
          sourceType: type,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Copper Player Demo')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _sourceController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Source URL or local file path',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () =>
                  _play(PlayerSourceType.auto, _sourceController.text.trim()),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Play (auto)'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () =>
                  _play(PlayerSourceType.native, _sourceController.text.trim()),
              child: const Text('Force native player'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => _play(
                PlayerSourceType.webView,
                _sourceController.text.trim(),
              ),
              child: const Text('Force WebView'),
            ),
            const SizedBox(height: 24),
            const Text(
              'Embed example',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => _play(PlayerSourceType.webView, _testEmbed),
              child: const Text('Play vidsrc embed'),
            ),
            const Spacer(),
            const Text(
              'Windows/Linux WebView requires copper_player_cef.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.white54),
            ),
          ],
        ),
      ),
    );
  }
}
