import 'package:cube_x_app/features/settings/settings_page.dart';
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

  testWidgets('SettingsPage shows WiFi section', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const SettingsPage()),
    );
    expect(find.text('WiFi 配网'), findsOneWidget);
  });

  testWidgets('SettingsPage shows carousel section', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const SettingsPage()),
    );
    expect(find.text('轮播配置'), findsOneWidget);
  });

  testWidgets('SettingsPage shows Claude Code switch', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const SettingsPage()),
    );
    await tester.pump();
    expect(find.text('Claude Code'), findsOneWidget);
    expect(find.byKey(const Key('claude-code-switch')), findsOneWidget);
  });

  testWidgets('SettingsPage shows device info section', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const SettingsPage()),
    );
    expect(find.text('设备信息'), findsOneWidget);
  });

  testWidgets('SettingsPage shows about section', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const SettingsPage()),
    );
    await tester.scrollUntilVisible(
      find.text('关于'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('关于'), findsOneWidget);
  });

  testWidgets('SettingsPage renders scaffold without crashing', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithProviders(const SettingsPage()),
    );
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
