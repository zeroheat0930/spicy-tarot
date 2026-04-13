import 'package:flutter_test/flutter_test.dart';

import 'package:spicy_tarot/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SpicyTarotApp());
    await tester.pump();

    expect(find.textContaining('매운맛 팩폭 타로'), findsOneWidget);
  });
}
