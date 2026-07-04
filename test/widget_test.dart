// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:first_app/main.dart';

void main() {
  testWidgets('Dashboard renders and navigates to Check-in', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Visitor Management'), findsOneWidget);
    expect(find.text('New Check-in'), findsOneWidget);

    await tester.tap(find.text('New Check-in'));
    await tester.pumpAndSettle();

    expect(find.text('Visitor Check-in'), findsOneWidget);
  });
}
