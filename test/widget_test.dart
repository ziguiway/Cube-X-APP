import 'package:cube_x_app/app.dart';
import 'package:cube_x_app/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_device_repository.dart';

void main() {
  testWidgets('app smoke', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deviceRepositoryProvider.overrideWithValue(FakeDeviceRepository()),
        ],
        child: const CubeXApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cube-X'), findsOneWidget);
  });
}
