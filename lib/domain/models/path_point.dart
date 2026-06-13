import 'dart:math';
import 'dart:ui';

/// 路径上的一个采样点，包含位置和朝向。
class PathPoint {
  const PathPoint({required this.position, required this.heading});

  final Offset position;

  /// 从上一个点到这个点的朝向（弧度）。
  /// 0 = 右, pi/2 = 下, -pi/2 = 上, pi/-pi = 左。
  final double heading;

  /// 朝向角度（度），用于 UI 显示。
  double get headingDegrees => heading * 180 / pi;
}

/// 将连续路径点列表转换为均匀采样的 [PathPoint] 列表。
List<PathPoint> resamplePath(
  List<Offset> rawPoints, {
  double spacing = 12.0,
}) {
  if (rawPoints.length < 2) {
    return rawPoints
        .map((p) => PathPoint(position: p, heading: 0))
        .toList();
  }

  final result = <PathPoint>[];
  result.add(PathPoint(position: rawPoints.first, heading: 0));

  double accumulated = 0;

  for (var i = 1; i < rawPoints.length; i++) {
    final prev = rawPoints[i - 1];
    final cur = rawPoints[i];
    final segLen = (cur - prev).distance;
    accumulated += segLen;

    while (accumulated >= spacing) {
      final overshoot = accumulated - spacing;
      final ratio = (segLen - overshoot) / segLen;
      final pos = Offset(
        prev.dx + (cur.dx - prev.dx) * ratio,
        prev.dy + (cur.dy - prev.dy) * ratio,
      );
      final heading = atan2(cur.dy - prev.dy, cur.dx - prev.dx);
      result.add(PathPoint(position: pos, heading: heading));
      accumulated -= spacing;
    }
  }

  final last = rawPoints.last;
  final lastSample = result.last.position;
  if ((last - lastSample).distance > spacing * 0.3) {
    final prev = rawPoints[rawPoints.length - 2];
    final heading = atan2(last.dy - prev.dy, last.dx - prev.dx);
    result.add(PathPoint(position: last, heading: heading));
  }

  return result;
}
