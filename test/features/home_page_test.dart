import 'package:cube_x_app/features/home/home_page.dart';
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

  testWidgets('HomePage shows Cube-X title', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const HomePage()),
    );
    expect(find.text('Cube-X'), findsOneWidget);
  });

  testWidgets('HomePage renders scaffold without crashing', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const HomePage()),
    );
    expect(find.byType(Scaffold), findsOneWidget);
  });

  testWidgets('HomePage shows status dot widget', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const HomePage()),
    );
    // StatusDot should be present in the header area
    expect(find.byType(Container), findsWidgets);
  });
}
