import 'package:cube_x_app/app.dart';
import 'package:cube_x_app/design/colors.dart';
import 'package:cube_x_app/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_device_repository.dart';

void main() {
  Widget createAppUnderTest() {
    return ProviderScope(
      overrides: [
        deviceRepositoryProvider.overrideWithValue(FakeDeviceRepository()),
      ],
      child: const CubeXApp(),
    );
  }

  testWidgets('CubeXApp uses MaterialApp.router', (tester) async {
    await tester.pumpWidget(createAppUnderTest());
    expect(find.byType(MaterialApp), findsOneWidget);

    // Verify it is actually a MaterialApp.router (not plain MaterialApp)
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.routerConfig, isNotNull);
  });

  testWidgets('CubeXApp uses Swiss-minimal theme with correct colors',
      (tester) async {
    await tester.pumpWidget(createAppUnderTest());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    final theme = app.theme!;

    // Verify primary color
    expect(theme.colorScheme.primary, AppColors.primary);
    // Verify secondary/accent color
    expect(theme.colorScheme.secondary, AppColors.accent);
    // Verify scaffold background
    expect(theme.scaffoldBackgroundColor, AppColors.background);
    // Verify Material 3
    expect(theme.useMaterial3, true);
  });

  testWidgets('CubeXApp theme uses correct card theme', (tester) async {
    await tester.pumpWidget(createAppUnderTest());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    final theme = app.theme!;

    expect(theme.cardTheme.elevation, 0);
    expect(theme.cardTheme.shape, isA<RoundedRectangleBorder>());
    final shape = theme.cardTheme.shape as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(16));
  });
}
