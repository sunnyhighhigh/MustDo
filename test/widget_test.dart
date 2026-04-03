import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:must_do_app/main.dart';

void main() {
  testWidgets('adds a task and moves it to tasks done when completed', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 1400));
    await tester.pumpWidget(const MustDoApp(forcePreviewMode: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Must Do'), findsOneWidget);
    expect(find.text('No excuses, Just Actions'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      'Book dentist appointment',
    );
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('Book dentist appointment'), findsOneWidget);

    await tester.ensureVisible(find.byType(Checkbox).first);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();

    expect(find.text('Tasks Done'), findsOneWidget);
    expect(find.text('Book dentist appointment'), findsOneWidget);
  });
}
