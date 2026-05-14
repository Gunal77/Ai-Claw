import 'package:flutter_test/flutter_test.dart';

import 'package:ai_claw_assistant/main.dart';

void main() {
  testWidgets('AI Claw app builds and shows main shell', (WidgetTester tester) async {
    await tester.pumpWidget(const AiClawApp());
    await tester.pump();
    // HomeScreen runs repeating mic-pulse animation — avoid pumpAndSettle (never completes).
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('AI CLAW'), findsOneWidget);
    expect(find.text('VOICE'), findsOneWidget);
  });
}
