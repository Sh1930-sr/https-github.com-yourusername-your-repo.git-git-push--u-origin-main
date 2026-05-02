// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/screens/auth_screen.dart';

void main() {
  testWidgets('WeddingShootApp shows auth screen when signed out', (
    WidgetTester tester,
  ) async {
    final auth = MockFirebaseAuth(signedIn: false);

    await tester.pumpWidget(WeddingShootApp(auth: auth));
    await tester.pump();

    expect(find.byType(AuthScreen), findsOneWidget);
  });

  testWidgets('WeddingShootApp shows dashboard when signed in', (
    WidgetTester tester,
  ) async {
    final user = MockUser(
      isAnonymous: false,
      uid: 'test-user',
      email: 'test@example.com',
    );
    final auth = MockFirebaseAuth(signedIn: true, mockUser: user);

    await tester.pumpWidget(WeddingShootApp(auth: auth));
    await tester.pump();

    expect(find.byType(OwnerDashboardScreen), findsOneWidget);
  });
}
