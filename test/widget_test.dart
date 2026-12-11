import 'package:flutter_test/flutter_test.dart';

import 'package:guess_me/main.dart';

void main() {
  testWidgets('GuessMeApp shows the home screen', (tester) async {
    await tester.pumpWidget(const GuessMeApp());
    expect(find.text('مين أنا؟'), findsWidgets);
  });
}
