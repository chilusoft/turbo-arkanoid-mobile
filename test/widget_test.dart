import 'package:flutter_test/flutter_test.dart';
import 'package:turbo_arkanoid_mobile/main.dart';

void main() {
  testWidgets('Game app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const GameApp());
    expect(find.byType(GameApp), findsOneWidget);
  });
}
