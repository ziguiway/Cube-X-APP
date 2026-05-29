import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/ble/ble_constants.dart';
import '../../design/decorations.dart';

/// Geometry aligned with Cube-X RoboEyes defaults (`FluxGarage_RoboEyes.h`, 128×64).
class _RoboEyesLayout {
  static const int screenWidth = 128;
  static const int screenHeight = 64;
  static const int eyeWidth = 36;
  static const int eyeHeight = 36;
  static const double borderRadius = 8;
  static const int spaceBetween = 10;

  static int get screenConstraintX =>
      screenWidth - eyeWidth - spaceBetween - eyeWidth;

  static int get screenConstraintY => screenHeight - eyeHeight;

  static ({int x, int y}) leftEyeOrigin(String position) {
    final maxX = screenConstraintX;
    final maxY = screenConstraintY;
    return switch (position) {
      EyePositions.n => (x: maxX ~/ 2, y: 0),
      EyePositions.ne => (x: maxX, y: 0),
      EyePositions.e => (x: maxX, y: maxY ~/ 2),
      EyePositions.se => (x: maxX, y: maxY),
      EyePositions.s => (x: maxX ~/ 2, y: maxY),
      EyePositions.sw => (x: 0, y: maxY),
      EyePositions.w => (x: 0, y: maxY ~/ 2),
      EyePositions.nw => (x: 0, y: 0),
      _ => (x: maxX ~/ 2, y: maxY ~/ 2),
    };
  }

  static ({int x, int y}) rightEyeOrigin(int leftX, int leftY) => (
        x: leftX + eyeWidth + spaceBetween,
        y: leftY,
      );
}

/// Static frame matching firmware `drawEyes()` (no blink/idle animation).
class _RoboEyesPainter extends CustomPainter {
  _RoboEyesPainter({required this.mood, required this.eyePosition});

  final String mood;
  final String eyePosition;

  @override
  void paint(Canvas canvas, Size size) {
    const bg = Colors.black;
    const eye = Colors.white;

    final scale = math.min(
      size.width / _RoboEyesLayout.screenWidth,
      size.height / _RoboEyesLayout.screenHeight,
    );
    final dx = (size.width - _RoboEyesLayout.screenWidth * scale) / 2;
    final dy = (size.height - _RoboEyesLayout.screenHeight * scale) / 2;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale);

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 128, 64),
      Paint()..color = bg,
    );

    final left = _RoboEyesLayout.leftEyeOrigin(eyePosition);
    final right = _RoboEyesLayout.rightEyeOrigin(left.x, left.y);
    final w = _RoboEyesLayout.eyeWidth.toDouble();
    final h = _RoboEyesLayout.eyeHeight.toDouble();
    final r = _RoboEyesLayout.borderRadius;

    final eyePaint = Paint()..color = eye;
    final lidPaint = Paint()..color = bg;

    for (final origin in [(left.x, left.y), (right.x, right.y)]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(origin.$1.toDouble(), origin.$2.toDouble(), w, h),
          Radius.circular(r),
        ),
        eyePaint,
      );
    }

    final lidH = _RoboEyesLayout.eyeHeight ~/ 2;
    switch (mood) {
      case ExpressionMoods.tired:
        _tiredLid(canvas, left.x, left.y, w, lidH, lidPaint, leftEye: true);
        _tiredLid(canvas, right.x, right.y, w, lidH, lidPaint, leftEye: false);
      case ExpressionMoods.angry:
        _angryLid(canvas, left.x, left.y, w, lidH, lidPaint, leftEye: true);
        _angryLid(canvas, right.x, right.y, w, lidH, lidPaint, leftEye: false);
      case ExpressionMoods.happy:
        _happyLid(canvas, left.x, left.y, w, h, lidH, r, lidPaint);
        _happyLid(canvas, right.x, right.y, w, h, lidH, r, lidPaint);
      default:
        break;
    }

    canvas.restore();
  }

  void _tiredLid(
    Canvas canvas,
    int x,
    int y,
    double w,
    int lidH,
    Paint paint, {
    required bool leftEye,
  }) {
    final path = Path();
    if (leftEye) {
      path
        ..moveTo(x.toDouble(), y - 1.0)
        ..lineTo(x + w, y - 1.0)
        ..lineTo(x.toDouble(), y + lidH - 1.0);
    } else {
      path
        ..moveTo(x.toDouble(), y - 1.0)
        ..lineTo(x + w, y - 1.0)
        ..lineTo(x + w, y + lidH - 1.0);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _angryLid(
    Canvas canvas,
    int x,
    int y,
    double w,
    int lidH,
    Paint paint, {
    required bool leftEye,
  }) {
    final path = Path();
    if (leftEye) {
      path
        ..moveTo(x.toDouble(), y - 1.0)
        ..lineTo(x + w, y - 1.0)
        ..lineTo(x + w, y + lidH - 1.0);
    } else {
      path
        ..moveTo(x.toDouble(), y - 1.0)
        ..lineTo(x + w, y - 1.0)
        ..lineTo(x.toDouble(), y + lidH - 1.0);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _happyLid(
    Canvas canvas,
    int x,
    int y,
    double w,
    double h,
    int offset,
    double r,
    Paint paint,
  ) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 1.0, (y + h) - offset + 1, w + 2, h),
        Radius.circular(r),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _RoboEyesPainter old) =>
      old.mood != mood || old.eyePosition != eyePosition;
}

class EyePreview extends StatelessWidget {
  const EyePreview({
    super.key,
    required this.mood,
    this.eyePosition = EyePositions.dflt,
  });

  final String mood;
  final String eyePosition;

  static const _moodLabels = {
    ExpressionMoods.happy: '开心',
    ExpressionMoods.dflt: '默认',
    ExpressionMoods.tired: '疲倦',
    ExpressionMoods.angry: '生气',
  };

  @override
  Widget build(BuildContext context) {
    final moodLabel = _moodLabels[mood] ?? '默认';

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: AppDecorations.screenBezel,
      child: Container(
        height: 156,
        decoration: AppDecorations.screenPanel,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _RoboEyesPainter(mood: mood, eyePosition: eyePosition),
            ),
            const PixelGridOverlay(),
            Positioned(top: 10, right: 10, child: _LiveBadge()),
            Positioned(left: 10, bottom: 10, child: _MoodChip(label: moodLabel)),
            Positioned(
              right: 10,
              bottom: 10,
              child: Text(
                '预览',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.35),
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveBadge extends StatefulWidget {
  @override
  State<_LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<_LiveBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.35),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: Tween(begin: 0.45, end: 1.0).animate(
              CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
            ),
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFF34C759),
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 5),
          const Text(
            'LIVE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodChip extends StatelessWidget {
  const _MoodChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
