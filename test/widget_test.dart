// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pos/main.dart';

void main() {
testWidgets('Counter increments smoke test', (WidgetTester tester) async {
  // Build our app and trigger a frame.
  // This is necessary to render the widgets and make them available for testing.
  await tester.pumpWidget(const MyApp());

  // Verify that our counter starts at 0.
  // We expect to find exactly one widget with the text '0'.
  expect(find.text('0'), findsOneWidget);
  // We expect not to find any widgets with the text '1'.
  expect(find.text('1'), findsNothing);

  // Tap the '+' icon and trigger a frame.
  // This simulates a user tap on the '+' icon.
  await tester.tap(find.byIcon(Icons.add));
  // Trigger a frame to update the widget tree.
  await tester.pump();
  // Wait for 1 second to ensure the animation has completed.
  await Future.delayed(const Duration(seconds: 1));

  // Verify that our counter has incremented.
  // We expect not to find any widgets with the text '0' anymore.
  expect(find.text('0'), findsNothing);
  // We expect to find exactly one widget with the text '1'.
  expect(find.text('1'), findsOneWidget);
});
}
