import 'package:flutter_test/flutter_test.dart';
import 'package:volt.AI/main.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const VoltAIApp());
    await tester.pump();
    
    // Verify splash screen shows app name
    expect(find.text('VOLT.AI'), findsOneWidget);
  });
}
