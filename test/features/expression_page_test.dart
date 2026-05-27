import 'package:cube_x_app/features/expression/expression_page.dart';
import 'package:cube_x_app/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fake_device_repository.dart';

void main() {
  Widget wrapWithProviders(Widget child) {
    return ProviderScope(
      overrides: [
        deviceRepositoryProvider.overrideWithValue(FakeDeviceRepository()),
      ],
      child: MaterialApp(home: child),
    );
  }

  testWidgets('ExpressionPage shows mood section', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const ExpressionPage()),
    );
    expect(find.text('心情'), findsOneWidget);
  });

  testWidgets('ExpressionPage shows animation section', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const ExpressionPage()),
    );
    expect(find.text('动画'), findsOneWidget);
  });

  testWidgets('ExpressionPage shows eye position section', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const ExpressionPage()),
    );
    expect(find.text('视线'), findsOneWidget);
  });

  testWidgets('ExpressionPage shows mood options', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const ExpressionPage()),
    );
    expect(find.text('开心'), findsOneWidget);
    // "默认" appears in both mood selector and eye position section
    expect(find.text('默认'), findsWidgets);
    expect(find.text('疲倦'), findsOneWidget);
    expect(find.text('生气'), findsOneWidget);
  });

  testWidgets('ExpressionPage shows animation buttons', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const ExpressionPage()),
    );
    expect(find.text('眨眼'), findsOneWidget);
    expect(find.text('困惑'), findsOneWidget);
    expect(find.text('大笑'), findsOneWidget);
  });

  testWidgets('ExpressionPage shows eye position buttons', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const ExpressionPage()),
    );
    expect(find.text('左看'), findsOneWidget);
    expect(find.text('默认'), findsWidgets);
    expect(find.text('右看'), findsOneWidget);
  });

  testWidgets('ExpressionPage renders without crashing', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const ExpressionPage()),
    );
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
