import '../../core/ble/ble_constants.dart';

/// 轮播可选页面元数据（与固件 page_id 一致）。
class CarouselPageInfo {
  const CarouselPageInfo({
    required this.id,
    required this.label,
    required this.emoji,
  });

  final int id;
  final String label;
  final String emoji;
}

abstract final class CarouselPageCatalog {
  static const all = <CarouselPageInfo>[
    CarouselPageInfo(id: PageIds.time, label: '时钟', emoji: '🕐'),
    CarouselPageInfo(id: PageIds.crypto, label: '加密', emoji: '₿'),
    CarouselPageInfo(id: PageIds.weather, label: '天气', emoji: '☁️'),
    CarouselPageInfo(id: PageIds.market, label: '行情', emoji: '📈'),
    CarouselPageInfo(id: PageIds.expression, label: '表情', emoji: '😊'),
    CarouselPageInfo(id: PageIds.smartHome, label: '家居', emoji: '🏠'),
  ];

  static CarouselPageInfo info(int id) =>
      all.firstWhere((p) => p.id == id, orElse: () => all.first);

  static String label(int id) => info(id).label;
  static String emoji(int id) => info(id).emoji;
}
