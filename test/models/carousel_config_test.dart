import 'package:cube_x_app/domain/models/carousel_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parse rotate with uniform dwell', () {
    final config = CarouselConfig.fromDataPayload('rotate,3,2,1,0,15000');
    expect(config.mode, CarouselMode.rotate);
    expect(config.pageOrder, [3, 2, 1, 0]);
    expect(config.uniformDwellMs, 15000);
    expect(config.hasUniformDwell, isTrue);
  });

  test('parse rotate with per-page dwell', () {
    final config =
        CarouselConfig.fromDataPayload('rotate,3,2,1,0,10000,5000,15000,20000');
    expect(config.pageOrder, [3, 2, 1, 0]);
    expect(config.dwellMs, [10000, 5000, 15000, 20000]);
    expect(config.hasUniformDwell, isFalse);
  });

  test('parse fixed with list and dwell', () {
    final config = CarouselConfig.fromDataPayload('fixed,0,3,2,1,0,15000');
    expect(config.mode, CarouselMode.fixed);
    expect(config.fixedPageId, 0);
    expect(config.pageOrder, [3, 2, 1, 0]);
    expect(config.uniformDwellMs, 15000);
  });

  test('parse legacy fixed mode', () {
    final config = CarouselConfig.fromDataPayload('fixed,2');
    expect(config.mode, CarouselMode.fixed);
    expect(config.fixedPageId, 2);
  });

  test('parse bare rotate', () {
    final config = CarouselConfig.fromDataPayload('rotate');
    expect(config.mode, CarouselMode.rotate);
    expect(config.pageOrder, CarouselDefaults.pageOrder);
  });

  test('applyCommands rotate with order and dwell', () {
    const config = CarouselConfig(
      mode: CarouselMode.rotate,
      pageOrder: [0, 4, 3, 2, 1],
      dwellMs: [10000],
    );
    expect(
      config.applyCommands,
      ['SET_CAROUSEL:rotate,0,4,3,2,1', 'SET_CAROUSEL:dwell,10000'],
    );
  });

  test('applyCommands fixed', () {
    const config = CarouselConfig(mode: CarouselMode.fixed, fixedPageId: 2);
    expect(config.applyCommands, ['SET_CAROUSEL:fixed,2']);
  });

  test('format dwell seconds', () {
    const config = CarouselConfig(
      mode: CarouselMode.rotate,
      dwellMs: [15000],
    );
    expect(config.formatDwellSeconds(), '15 秒');
  });
}
