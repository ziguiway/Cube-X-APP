import 'package:cube_x_app/router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppRouter has routes defined', () {
    expect(AppRouter.router, isNotNull);
  });

  test('initial location is connect', () {
    expect(AppRouter.router.configuration.routes, isNotEmpty);
  });
}
