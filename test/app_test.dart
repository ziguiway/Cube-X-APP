import 'package:cube_x_app/app.dart';
import 'package:cube_x_app/core/storage/device_pairing_store.dart';
import 'package:cube_x_app/design/colors.dart';
import 'package:cube_x_app/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_device_repository.dart';

void main() {
  Future<Widget> createAppUnderTest() async {
    SharedPreferences.setMockInitialValues({});
    final pairingStore = await DevicePairingStore.create();
    return ProviderScope(
      overrides: [
        deviceRepositoryProvider.overrideWithValue(FakeDeviceRepository()),
        devicePairingStoreProvider.overrideWithValue(pairingStore),
      ],
      child: const CubeXApp(),
    );
  }

  testWidgets('CubeXApp uses MaterialApp.router', (tester) async {
    await tester.pumpWidget(await createAppUnderTest());
    expect(find.byType(MaterialApp), findsOneWidget);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.routerConfig, isNotNull);
  });

  testWidgets('CubeXApp uses Swiss-minimal theme with correct colors',
      (tester) async {
    await tester.pumpWidget(await createAppUnderTest());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    final theme = app.theme!;

    expect(theme.colorScheme.primary, AppColors.primary);
    expect(theme.colorScheme.secondary, AppColors.accent);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
    expect(theme.useMaterial3, true);
  });

  testWidgets('CubeXApp theme uses correct card theme', (tester) async {
    await tester.pumpWidget(await createAppUnderTest());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    final theme = app.theme!;

    expect(theme.cardTheme.elevation, 0);
    expect(theme.cardTheme.shape, isA<RoundedRectangleBorder>());
    final shape = theme.cardTheme.shape as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(20));
  });
}
