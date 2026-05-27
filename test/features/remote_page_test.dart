import 'package:cube_x_app/features/remote/remote_page.dart';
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

  testWidgets('RemotePage shows motor control section', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const RemotePage()),
    );
    expect(find.text('电机控制'), findsOneWidget);
  });

  testWidgets('RemotePage shows page switcher', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const RemotePage()),
    );
    expect(find.text('页面切换'), findsOneWidget);
  });
}
