import 'package:flutter/material.dart';

import '../../../design/colors.dart';
import '../../../domain/models/path_point.dart';

/// 画布组件：用户手指画路径，显示原始线和采样点。
class DrawCanvas extends StatelessWidget {
  const DrawCanvas({
    super.key,
    required this.rawPoints,
    required this.sampledPoints,
    this.executedCount = 0,
    this.isLive = false,
  });

  final List<Offset> rawPoints;
  final List<PathPoint> sampledPoints;
  final int executedCount;
  final bool isLive;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DrawCanvasPainter(
        rawPoints: rawPoints,
        sampledPoints: sampledPoints,
        executedCount: executedCount,
        isLive: isLive,
      ),
      size: Size.infinite,
    );
  }
}

class _DrawCanvasPainter extends CustomPainter {
  _DrawCanvasPainter({
    required this.rawPoints,
    required this.sampledPoints,
    required this.executedCount,
    required this.isLive,
  });

  final List<Offset> rawPoints;
  final List<PathPoint> sampledPoints;
  final int executedCount;
  final bool isLive;

  @override
  void paint(Canvas canvas, Size size) {
    // 原始路径（浅灰细线）
    if (rawPoints.length > 1) {
      final rawPath = Path()..moveTo(rawPoints[0].dx, rawPoints[0].dy);
      for (var i = 1; i < rawPoints.length; i++) {
        rawPath.lineTo(rawPoints[i].dx, rawPoints[i].dy);
      }
      canvas.drawPath(
        rawPath,
        Paint()
          ..color = AppColors.textPrimary.withOpacity(0.12)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    if (sampledPoints.length < 2) return;

    // 已执行部分（绿色）
    if (executedCount > 0) {
      final end = executedCount.clamp(0, sampledPoints.length);
      final execPath = Path()
        ..moveTo(
          sampledPoints[0].position.dx,
          sampledPoints[0].position.dy,
        );
      for (var i = 1; i < end; i++) {
        execPath.lineTo(
          sampledPoints[i].position.dx,
          sampledPoints[i].position.dy,
        );
      }
      canvas.drawPath(
        execPath,
        Paint()
          ..color = AppColors.mint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // 未执行部分（珊瑚色）
    final remainStart = executedCount.clamp(0, sampledPoints.length - 1);
    final remainPath = Path()
      ..moveTo(
        sampledPoints[remainStart].position.dx,
        sampledPoints[remainStart].position.dy,
      );
    for (var i = remainStart + 1; i < sampledPoints.length; i++) {
      remainPath.lineTo(
        sampledPoints[i].position.dx,
        sampledPoints[i].position.dy,
      );
    }
    canvas.drawPath(
      remainPath,
      Paint()
        ..color = AppColors.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // 采样点标记
    for (var i = 0; i < sampledPoints.length; i++) {
      final pt = sampledPoints[i].position;
      final done = i < executedCount;
      canvas.drawCircle(
        pt,
        done ? 3.5 : 2.5,
        Paint()
          ..color =
              done ? AppColors.mint : AppColors.accent.withOpacity(0.6),
      );
    }

    // 起点（绿圆）
    canvas.drawCircle(
      sampledPoints.first.position,
      7,
      Paint()..color = AppColors.mint,
    );
    canvas.drawCircle(
      sampledPoints.first.position,
      7,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // 终点（红圆）
    final last = sampledPoints.last.position;
    canvas.drawCircle(last, 7, Paint()..color = AppColors.accent);
    canvas.drawCircle(
      last,
      7,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // 当前执行位置（脉冲圆环）
    if (executedCount > 0 && executedCount < sampledPoints.length) {
      final cp = sampledPoints[executedCount].position;
      canvas.drawCircle(
        cp,
        9,
        Paint()
          ..color = AppColors.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
  }

  @override
  bool shouldRepaint(_DrawCanvasPainter oldDelegate) {
    return rawPoints != oldDelegate.rawPoints ||
        sampledPoints != oldDelegate.sampledPoints ||
        executedCount != oldDelegate.executedCount ||
        isLive != oldDelegate.isLive;
  }
}
