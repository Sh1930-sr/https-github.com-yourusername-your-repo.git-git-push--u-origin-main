import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';

void main() {
  testWidgets('main ...', (tester) async {
    await tester.pumpWidget(const SizedBox());

    expect(find.byType(SizedBox), findsOneWidget);
  });
}
