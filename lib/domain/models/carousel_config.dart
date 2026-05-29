import 'package:flutter/foundation.dart';

import '../../core/ble/ble_constants.dart';

/// 固件默认：行情→天气→加密→时钟，每页 15 秒（见 page_carousel.h）。
abstract final class CarouselDefaults {
  static const pageOrder = [3, 2, 1, 0];
  static const dwellMs = 15000;
  static const minDwellMs = 1000;
  static const maxDwellMs = 600000;
}

enum CarouselMode { rotate, fixed }

/// GET_CAROUSEL / STATUS.carousel 解析结果，可生成 SET_CAROUSEL 命令序列。
class CarouselConfig {
  const CarouselConfig({
    required this.mode,
    this.fixedPageId,
    this.pageOrder = CarouselDefaults.pageOrder,
    this.dwellMs = const [CarouselDefaults.dwellMs],
  });

  final CarouselMode mode;
  final int? fixedPageId;
  final List<int> pageOrder;
  final List<int> dwellMs;

  factory CarouselConfig.defaults() => const CarouselConfig(
        mode: CarouselMode.rotate,
      );

  bool get hasUniformDwell =>
      dwellMs.length == 1 ||
      (dwellMs.isNotEmpty && dwellMs.every((d) => d == dwellMs.first));

  int get uniformDwellMs =>
      dwellMs.isEmpty ? CarouselDefaults.dwellMs : dwellMs.first;

  List<int> get expandedDwellMs {
    if (pageOrder.isEmpty) return dwellMs;
    if (dwellMs.length == pageOrder.length) return List<int>.from(dwellMs);
    return List.filled(pageOrder.length, uniformDwellMs);
  }

  static CarouselConfig fromDataPayload(String payload) {
    if (payload.isEmpty) return CarouselConfig.defaults();

    final parts = payload.split(',');
    final head = parts.first;

    if (head == 'fixed') {
      final fixedId =
          parts.length > 1 ? int.tryParse(parts[1]) ?? PageIds.time : PageIds.time;
      final rest = parts.length > 2 ? parts.sublist(2) : const <String>[];
      final parsed = _splitPagesAndDwell(rest);
      return CarouselConfig(
        mode: CarouselMode.fixed,
        fixedPageId: fixedId,
        pageOrder: parsed.pages,
        dwellMs: parsed.dwell,
      );
    }

    if (head == 'rotate') {
      final rest = parts.length > 1 ? parts.sublist(1) : const <String>[];
      final parsed = _splitPagesAndDwell(rest);
      return CarouselConfig(
        mode: CarouselMode.rotate,
        pageOrder: parsed.pages,
        dwellMs: parsed.dwell,
      );
    }

    if (payload.startsWith('fixed,')) {
      final fixedId = int.tryParse(payload.substring(6));
      return CarouselConfig(
        mode: CarouselMode.fixed,
        fixedPageId: fixedId,
      );
    }

    return CarouselConfig.defaults();
  }

  static ({List<int> pages, List<int> dwell}) _splitPagesAndDwell(
    List<String> tokens,
  ) {
    if (tokens.isEmpty) {
      return (
        pages: List<int>.from(CarouselDefaults.pageOrder),
        dwell: [CarouselDefaults.dwellMs],
      );
    }

    final ints = <int>[];
    for (final t in tokens) {
      final v = int.tryParse(t.trim());
      if (v != null) ints.add(v);
    }
    if (ints.isEmpty) {
      return (
        pages: List<int>.from(CarouselDefaults.pageOrder),
        dwell: [CarouselDefaults.dwellMs],
      );
    }

    if (ints.length >= 2 && ints.last >= CarouselDefaults.minDwellMs) {
      final tail = ints.last;
      final body = ints.sublist(0, ints.length - 1);
      if (body.isNotEmpty && body.every((p) => p >= 0 && p <= 5)) {
        return (pages: body, dwell: [tail]);
      }
    }

    if (ints.length >= 4 && ints.length.isEven) {
      final n = ints.length ~/ 2;
      final pages = ints.sublist(0, n);
      final dwells = ints.sublist(n);
      if (pages.every((p) => p >= 0 && p <= 5) &&
          dwells.every((d) => d >= CarouselDefaults.minDwellMs)) {
        return (pages: pages, dwell: dwells);
      }
    }

    if (ints.every((p) => p >= 0 && p <= 5)) {
      return (pages: ints, dwell: [CarouselDefaults.dwellMs]);
    }

    return (
      pages: List<int>.from(CarouselDefaults.pageOrder),
      dwell: [CarouselDefaults.dwellMs],
    );
  }

  List<String> get applyCommands {
    if (mode == CarouselMode.fixed) {
      final id = fixedPageId ?? PageIds.time;
      return ['SET_CAROUSEL:fixed,$id'];
    }

    final cmds = <String>[];
    if (pageOrder.isNotEmpty) {
      cmds.add('SET_CAROUSEL:rotate,${pageOrder.join(',')}');
    } else {
      cmds.add('SET_CAROUSEL:rotate');
    }

    if (dwellMs.isEmpty) return cmds;

    if (hasUniformDwell) {
      cmds.add('SET_CAROUSEL:dwell,$uniformDwellMs');
    } else if (dwellMs.length == pageOrder.length) {
      cmds.add('SET_CAROUSEL:dwell,${dwellMs.join(',')}');
    }

    return cmds;
  }

  String get commandSignature => applyCommands.join('|');

  String formatDwellSeconds([int? ms]) {
    final value = ms ?? uniformDwellMs;
    if (value % 1000 == 0) {
      return '${value ~/ 1000} 秒';
    }
    return '${(value / 1000).toStringAsFixed(1)} 秒';
  }

  CarouselConfig copyWith({
    CarouselMode? mode,
    int? fixedPageId,
    List<int>? pageOrder,
    List<int>? dwellMs,
    bool clearFixedPageId = false,
  }) {
    return CarouselConfig(
      mode: mode ?? this.mode,
      fixedPageId: clearFixedPageId ? null : (fixedPageId ?? this.fixedPageId),
      pageOrder: pageOrder ?? List<int>.from(this.pageOrder),
      dwellMs: dwellMs ?? List<int>.from(this.dwellMs),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CarouselConfig &&
        mode == other.mode &&
        fixedPageId == other.fixedPageId &&
        listEquals(pageOrder, other.pageOrder) &&
        listEquals(dwellMs, other.dwellMs);
  }

  @override
  int get hashCode => Object.hash(
        mode,
        fixedPageId,
        Object.hashAll(pageOrder),
        Object.hashAll(dwellMs),
      );
}
