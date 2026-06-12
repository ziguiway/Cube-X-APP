/// 固件探索模式默认参数（与 explore_mode.h 一致）。
abstract final class ExploreDefaults {
  static const speedMin = 20;
  static const speedMax = 20;
  static const lookMinMs = 5000;
  static const lookMaxMs = 18000;
  static const moveMinMs = 800;
  static const moveMaxMs = 2500;
  static const mood = 'default';
  static const confusedChance = 15;
}

/// 探索模式参数配置。
///
/// 解析 `GET_EXPLORE_CONFIG` 返回的 `DATA:speed=20,20,look=...` 格式。
class ExploreConfig {
  const ExploreConfig({
    this.speedMin = ExploreDefaults.speedMin,
    this.speedMax = ExploreDefaults.speedMax,
    this.lookMinMs = ExploreDefaults.lookMinMs,
    this.lookMaxMs = ExploreDefaults.lookMaxMs,
    this.moveMinMs = ExploreDefaults.moveMinMs,
    this.moveMaxMs = ExploreDefaults.moveMaxMs,
    this.mood = ExploreDefaults.mood,
    this.confusedChance = ExploreDefaults.confusedChance,
  });

  final int speedMin;
  final int speedMax;
  final int lookMinMs;
  final int lookMaxMs;
  final int moveMinMs;
  final int moveMaxMs;
  final String mood;
  final int confusedChance;

  /// `speed=20,20,look=5000,18000,move=800,2500,mood=default,confused=15`
  static ExploreConfig? fromDataPayload(String payload) {
    if (payload.isEmpty) return null;

    try {
      int speedMin = ExploreDefaults.speedMin;
      int speedMax = ExploreDefaults.speedMax;
      int lookMinMs = ExploreDefaults.lookMinMs;
      int lookMaxMs = ExploreDefaults.lookMaxMs;
      int moveMinMs = ExploreDefaults.moveMinMs;
      int moveMaxMs = ExploreDefaults.moveMaxMs;
      String mood = ExploreDefaults.mood;
      int confusedChance = ExploreDefaults.confusedChance;

      final segments = payload.split(',');
      var i = 0;
      while (i < segments.length) {
        final seg = segments[i].trim();

        if (seg.startsWith('speed=')) {
          final val = seg.substring(6);
          final parts = val.split(',');
          if (parts.isNotEmpty) speedMin = int.tryParse(parts[0]) ?? speedMin;
          if (parts.length > 1) {
            speedMax = int.tryParse(parts[1]) ?? speedMax;
          } else {
            speedMax = speedMin;
          }
        } else if (seg.startsWith('look=')) {
          final val = seg.substring(5);
          final parts = val.split(',');
          if (parts.isNotEmpty) lookMinMs = int.tryParse(parts[0]) ?? lookMinMs;
          if (parts.length > 1) {
            lookMaxMs = int.tryParse(parts[1]) ?? lookMaxMs;
          } else {
            lookMaxMs = lookMinMs;
          }
        } else if (seg.startsWith('move=')) {
          final val = seg.substring(5);
          final parts = val.split(',');
          if (parts.isNotEmpty) moveMinMs = int.tryParse(parts[0]) ?? moveMinMs;
          if (parts.length > 1) {
            moveMaxMs = int.tryParse(parts[1]) ?? moveMaxMs;
          } else {
            moveMaxMs = moveMinMs;
          }
        } else if (seg.startsWith('mood=')) {
          mood = seg.substring(5);
        } else if (seg.startsWith('confused=')) {
          confusedChance = int.tryParse(seg.substring(9)) ?? confusedChance;
        }

        i++;
      }

      return ExploreConfig(
        speedMin: speedMin.clamp(0, 100),
        speedMax: speedMax.clamp(0, 100),
        lookMinMs: lookMinMs,
        lookMaxMs: lookMaxMs,
        moveMinMs: moveMinMs,
        moveMaxMs: moveMaxMs,
        mood: mood,
        confusedChance: confusedChance.clamp(0, 100),
      );
    } catch (_) {
      return null;
    }
  }

  ExploreConfig copyWith({
    int? speedMin,
    int? speedMax,
    int? lookMinMs,
    int? lookMaxMs,
    int? moveMinMs,
    int? moveMaxMs,
    String? mood,
    int? confusedChance,
  }) {
    return ExploreConfig(
      speedMin: speedMin ?? this.speedMin,
      speedMax: speedMax ?? this.speedMax,
      lookMinMs: lookMinMs ?? this.lookMinMs,
      lookMaxMs: lookMaxMs ?? this.lookMaxMs,
      moveMinMs: moveMinMs ?? this.moveMinMs,
      moveMaxMs: moveMaxMs ?? this.moveMaxMs,
      mood: mood ?? this.mood,
      confusedChance: confusedChance ?? this.confusedChance,
    );
  }

  /// 生成 BLE 命令列表，用于批量应用配置。
  List<String> get applyCommands {
    final cmds = <String>[];
    if (speedMin == speedMax) {
      cmds.add('SET_EXPLORE_SPEED:$speedMin');
    } else {
      cmds.add('SET_EXPLORE_SPEED:$speedMin,$speedMax');
    }
    cmds.add('SET_EXPLORE_LOOK:$lookMinMs,$lookMaxMs');
    cmds.add('SET_EXPLORE_MOVE:$moveMinMs,$moveMaxMs');
    cmds.add('SET_EXPLORE_MOOD:$mood');
    cmds.add('SET_EXPLORE_CONFUSED:$confusedChance');
    return cmds;
  }

  bool get isFixedSpeed => speedMin == speedMax;

  String formatSpeed() {
    if (isFixedSpeed) return '$speedMin%';
    return '$speedMin–$speedMax%';
  }

  String formatLookSeconds() {
    final min = (lookMinMs / 1000).toStringAsFixed(
      lookMinMs % 1000 == 0 ? 0 : 1,
    );
    final max = (lookMaxMs / 1000).toStringAsFixed(
      lookMaxMs % 1000 == 0 ? 0 : 1,
    );
    if (min == max) return '${min}s';
    return '$min–${max}s';
  }

  String formatMoveSeconds() {
    final min = (moveMinMs / 1000).toStringAsFixed(
      moveMinMs % 1000 == 0 ? 0 : 1,
    );
    final max = (moveMaxMs / 1000).toStringAsFixed(
      moveMaxMs % 1000 == 0 ? 0 : 1,
    );
    if (min == max) return '${min}s';
    return '$min–${max}s';
  }

  String get moodLabel => switch (mood) {
        'happy' => '开心',
        'tired' => '疲惫',
        'angry' => '生气',
        'default' => '默认',
        _ => mood,
      };

  static const List<String> moodOptions = [
    'default',
    'happy',
    'tired',
    'angry',
  ];

  static String moodEmoji(String m) => switch (m) {
        'happy' => '😊',
        'tired' => '😴',
        'angry' => '😠',
        'default' => '😐',
        _ => '❓',
      };

  @override
  bool operator ==(Object other) {
    return other is ExploreConfig &&
        speedMin == other.speedMin &&
        speedMax == other.speedMax &&
        lookMinMs == other.lookMinMs &&
        lookMaxMs == other.lookMaxMs &&
        moveMinMs == other.moveMinMs &&
        moveMaxMs == other.moveMaxMs &&
        mood == other.mood &&
        confusedChance == other.confusedChance;
  }

  @override
  int get hashCode => Object.hash(
        speedMin,
        speedMax,
        lookMinMs,
        lookMaxMs,
        moveMinMs,
        moveMaxMs,
        mood,
        confusedChance,
      );
}
