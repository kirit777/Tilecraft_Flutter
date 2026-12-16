import 'package:flutter_test/flutter_test.dart';
import 'package:tilecraft/main.dart';

void main() {
  testWidgets('Tilecraft splash renders app title', (WidgetTester tester) async {
    await tester.pumpWidget(const TilecraftApp());
    expect(find.text('Tilecraft'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
