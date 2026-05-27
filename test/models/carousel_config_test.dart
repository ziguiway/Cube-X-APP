import 'package:cube_x_app/domain/models/carousel_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parse rotate mode', () {
    final config = CarouselConfig.fromDataPayload('rotate');
    expect(config.mode, CarouselMode.rotate);
    expect(config.fixedPageId, isNull);
  });

  test('parse fixed mode with page id', () {
    final config = CarouselConfig.fromDataPayload('fixed,2');
    expect(config.mode, CarouselMode.fixed);
    expect(config.fixedPageId, 2);
  });

  test('parse empty payload returns rotate', () {
    final config = CarouselConfig.fromDataPayload('');
    expect(config.mode, CarouselMode.rotate);
  });

  test('toCommand for rotate', () {
    const config = CarouselConfig(mode: CarouselMode.rotate);
    expect(config.toCommand, 'SET_CAROUSEL:rotate');
  });

  test('toCommand for fixed', () {
    const config = CarouselConfig(mode: CarouselMode.fixed, fixedPageId: 3);
    expect(config.toCommand, 'SET_CAROUSEL:fixed,3');
  });
}
