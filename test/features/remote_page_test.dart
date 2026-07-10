import 'package:cube_x_app/features/remote/remote_page.dart';
import 'package:cube_x_app/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fake_device_repository.dart';

void main() {
  Widget wrapWithProviders(Widget child, {FakeDeviceRepository? repository}) {
    return ProviderScope(
      overrides: [
        deviceRepositoryProvider.overrideWithValue(
          repository ?? FakeDeviceRepository(),
        ),
      ],
      child: MaterialApp(home: child),
    );
  }

  testWidgets('RemotePage shows motor control section', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const RemotePage()),
    );
    expect(find.text('跑多快'), findsOneWidget);
  });

  testWidgets('RemotePage shows page switcher', (tester) async {
    await tester.pumpWidget(
      wrapWithProviders(const RemotePage()),
    );
    expect(find.text('换一换屏幕'), findsOneWidget);
  });

  testWidgets('RemotePage sends clock page id', (tester) async {
    final repository = FakeDeviceRepository();
    await tester.pumpWidget(
      wrapWithProviders(const RemotePage(), repository: repository),
    );

    await tester.tap(find.text('时钟'));
    await tester.pump();

    expect(repository.switchedPages, contains(0));
  });

  testWidgets('RemotePage sends expression page id', (tester) async {
    final repository = FakeDeviceRepository();
    await tester.pumpWidget(
      wrapWithProviders(const RemotePage(), repository: repository),
    );

    await tester.tap(find.text('表情'));
    await tester.pump();

    expect(repository.switchedPages, contains(4));
  });
}
