import 'package:cube_x_app/design/components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AppCard renders child', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppCard(child: Text('test')),
        ),
      ),
    );
    expect(find.text('test'), findsOneWidget);
  });

  testWidgets('AppButton renders label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppButton(label: 'Click', onPressed: () {}),
        ),
      ),
    );
    expect(find.text('Click'), findsOneWidget);
  });

  testWidgets('StatusDot renders with color', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StatusDot(active: true),
        ),
      ),
    );
    expect(find.byType(StatusDot), findsOneWidget);
  });
}
