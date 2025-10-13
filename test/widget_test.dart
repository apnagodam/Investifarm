// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:investifarm/main.dart';

void main() {
  testWidgets('InvestiFarm app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(ProviderScope(child: MyApp()));

    // Verify that the splash screen loads first
    expect(find.text('InvestiFarm'), findsOneWidget);
    expect(find.text('Smart Trading, Smart Growth'), findsOneWidget);

    // Wait for splash screen animation and navigation
    await tester.pumpAndSettle(const Duration(seconds: 4));

    // Verify that we've navigated to the main screen
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Portfolio'), findsOneWidget);
    expect(find.text('Wallet'), findsOneWidget);

    // Tap on Portfolio tab
    await tester.tap(find.text('Portfolio'));
    await tester.pump();

    // Verify portfolio screen shows
    expect(find.text('portfolio balance'), findsOneWidget);
  });
}
