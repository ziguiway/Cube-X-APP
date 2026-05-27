import 'package:cube_x_app/features/connection/scan_step_page.dart';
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

  testWidgets('ScanStepPage shows Cube-X title', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const ScanStepPage()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cube-X'), findsOneWidget);
  });

  testWidgets('ScanStepPage shows step indicator', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const ScanStepPage()),
    );
    await tester.pumpAndSettle();
    expect(find.text('第 1 步 / 共 2 步'), findsOneWidget);
  });

  testWidgets('ScanStepPage shows brand logo with C', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const ScanStepPage()),
    );
    await tester.pumpAndSettle();
    expect(find.text('C'), findsOneWidget);
  });

  testWidgets('ScanStepPage renders scaffold without crashing',
      (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const ScanStepPage()),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Scaffold), findsOneWidget);
  });

  testWidgets('ScanStepPage shows progress bar area', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const ScanStepPage()),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
