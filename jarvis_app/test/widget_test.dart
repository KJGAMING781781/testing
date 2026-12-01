import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis_app/main.dart';

void main() {
  testWidgets('Jarvis app renders command bar', (WidgetTester tester) async {
    await tester.pumpWidget(const JarvisApp());
    expect(find.text('Transmit a command...'), findsOneWidget);
  });
}
