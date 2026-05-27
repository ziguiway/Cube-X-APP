enum CarouselMode { rotate, fixed }

class CarouselConfig {
  const CarouselConfig({
    required this.mode,
    this.fixedPageId,
  });

  final CarouselMode mode;
  final int? fixedPageId;

  static CarouselConfig fromDataPayload(String payload) {
    if (payload.startsWith('fixed,')) {
      final pageId = int.tryParse(payload.substring(6));
      return CarouselConfig(mode: CarouselMode.fixed, fixedPageId: pageId);
    }
    return const CarouselConfig(mode: CarouselMode.rotate);
  }

  String get toCommand => switch (mode) {
        CarouselMode.rotate => 'SET_CAROUSEL:rotate',
        CarouselMode.fixed => 'SET_CAROUSEL:fixed,$fixedPageId',
      };
}
