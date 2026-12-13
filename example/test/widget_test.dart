import 'package:copper_player_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('demo screen renders', (tester) async {
    await tester.pumpWidget(const ExampleApp());

    expect(find.text('Copper Player Demo'), findsOneWidget);
    expect(find.text('Play (auto)'), findsOneWidget);
    expect(find.text('Play vidsrc embed'), findsOneWidget);
  });
}
