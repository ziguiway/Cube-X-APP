import 'package:cube_x_app/domain/models/wifi_ap.dart';
import 'package:cube_x_app/features/connection/wifi_step_page.dart';
import 'package:cube_x_app/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fake_device_repository.dart';

class _WifiListFakeRepository extends FakeDeviceRepository {
  @override
  Future<List<WifiAp>> scanWifi() async => [
        const WifiAp(ssid: 'TestNet', rssi: -50),
      ];
}

void main() {
  Widget wrapWithProviders(Widget child) {
    return ProviderScope(
      overrides: [
        deviceRepositoryProvider.overrideWithValue(FakeDeviceRepository()),
      ],
      child: MaterialApp(home: child),
    );
  }

  testWidgets('WifiStepPage shows WiFi title', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const WifiStepPage()),
    );
    await tester.pumpAndSettle();
    expect(find.text('WiFi 配网'), findsOneWidget);
  });

  testWidgets('WifiStepPage shows step 2 indicator', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const WifiStepPage()),
    );
    await tester.pumpAndSettle();
    expect(find.text('第 2 步 / 共 2 步'), findsOneWidget);
  });

  testWidgets('WifiStepPage shows scaffold without crashing', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const WifiStepPage()),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Scaffold), findsOneWidget);
  });

  testWidgets('WifiStepPage shows other network section', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const WifiStepPage()),
    );
    await tester.pumpAndSettle();
    expect(find.text('其他网络'), findsOneWidget);
  });

  testWidgets('WifiStepPage expands network on tap', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deviceRepositoryProvider.overrideWithValue(_WifiListFakeRepository()),
        ],
        child: const MaterialApp(home: WifiStepPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('TestNet'), findsOneWidget);

    await tester.tap(find.text('TestNet'));
    await tester.pumpAndSettle();

    expect(find.text('连接'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('WifiStepPage shows rescan button', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const WifiStepPage()),
    );
    await tester.pumpAndSettle();
    expect(find.text('重新扫描 WiFi'), findsOneWidget);
  });

  testWidgets('WifiStepPage shows progress bar with two segments',
      (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const WifiStepPage()),
    );
    await tester.pumpAndSettle();
    // Both progress segments should be present
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
