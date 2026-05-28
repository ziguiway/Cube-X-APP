import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'colors.dart';

/// Cute desk-robot avatar — chibi proportions, OLED eyes, soft blush (Mo-chan style).
class CubeRobotIcon extends StatelessWidget {
  const CubeRobotIcon({
    super.key,
    required this.size,
    this.online = true,
    this.glow = 0.5,
    this.accent,
    this.eyeStyle = CubeRobotEyeStyle.normal,
  });

  final double size;
  final bool online;
  final double glow;
  final Color? accent;
  final CubeRobotEyeStyle eyeStyle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: CubeRobotPainter(
          online: online,
          glow: glow.clamp(0.0, 1.0),
          accent: accent ?? (online ? AppColors.accent : AppColors.textMuted),
          eyeStyle: eyeStyle,
        ),
      ),
    );
  }
}

enum CubeRobotEyeStyle { normal, happy, focused, sleepy }

enum CubeRobotPageEyeStyle {
  clock,
  crypto,
  weather,
  market,
  expression,
  unknown,
}

extension CubeRobotPageEyeStyleX on CubeRobotPageEyeStyle {
  static CubeRobotPageEyeStyle fromPageId(int pageId) => switch (pageId) {
        0 => CubeRobotPageEyeStyle.clock,
        1 => CubeRobotPageEyeStyle.crypto,
        2 => CubeRobotPageEyeStyle.weather,
        3 => CubeRobotPageEyeStyle.market,
        4 => CubeRobotPageEyeStyle.expression,
        _ => CubeRobotPageEyeStyle.unknown,
      };

  CubeRobotEyeStyle get eyeStyle => switch (this) {
        CubeRobotPageEyeStyle.clock => CubeRobotEyeStyle.focused,
        CubeRobotPageEyeStyle.crypto => CubeRobotEyeStyle.normal,
        CubeRobotPageEyeStyle.weather => CubeRobotEyeStyle.sleepy,
        CubeRobotPageEyeStyle.market => CubeRobotEyeStyle.focused,
        CubeRobotPageEyeStyle.expression => CubeRobotEyeStyle.happy,
        CubeRobotPageEyeStyle.unknown => CubeRobotEyeStyle.normal,
      };
}

class CubeRobotPainter extends CustomPainter {
  CubeRobotPainter({
    required this.online,
    required this.glow,
    required this.accent,
    required this.eyeStyle,
  });

  final bool online;
  final double glow;
  final Color accent;
  final CubeRobotEyeStyle eyeStyle;

  static const _eyeGlow = Color(0xFF9EF4FF);
  static const _eyeCore = Color(0xFFFFFFFF);
  static const _eyeMid = Color(0xFFB8F5FF);
  static const _blush = Color(0xFFFF8FAB);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final cx = size.width / 2;

    // Chibi: big round head, tiny base.
    final bodyW = s * 0.78;
    final bodyH = s * 0.7;
    final bodyTop = s * 0.06;
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, bodyTop + bodyH / 2),
        width: bodyW,
        height: bodyH,
      ),
      Radius.circular(s * 0.24),
    );

    if (online && glow > 0.05) {
      canvas.drawRRect(
        bodyRect,
        Paint()
          ..color = accent.withOpacity(0.18 * glow)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.14),
      );
    }

    canvas.drawRRect(
      bodyRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF5C5C82),
            Color(0xFF3D3D5C),
            AppColors.primaryDeep,
          ],
          stops: [0.0, 0.45, 1.0],
        ).createShader(bodyRect.outerRect),
    );

    canvas.drawRRect(
      bodyRect,
      Paint()
        ..color = Colors.white.withOpacity(0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.02,
    );

    // Soft highlight on head.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - bodyW * 0.12, bodyTop + bodyH * 0.22),
        width: bodyW * 0.35,
        height: bodyH * 0.18,
      ),
      Paint()..color = Colors.white.withOpacity(0.08),
    );

    _drawCuteAntenna(canvas, cx - bodyW * 0.34, bodyTop + s * 0.04, s, -0.15);
    _drawCuteAntenna(canvas, cx + bodyW * 0.34, bodyTop + s * 0.04, s, 0.15);

    final screenRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, bodyTop + bodyH * 0.5),
        width: bodyW * 0.78,
        height: bodyH * 0.58,
      ),
      Radius.circular(s * 0.12),
    );
    canvas.drawRRect(
      screenRect,
      Paint()..color = const Color(0xFF12121C),
    );
    canvas.drawRRect(
      screenRect,
      Paint()
        ..color = Colors.white.withOpacity(0.07)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.014,
    );

    if (online) {
      _drawBlush(canvas, screenRect, s);
    }

    _drawFace(canvas, screenRect, s);

    // Stubby cute feet.
    final footY = bodyTop + bodyH + s * 0.04;
    for (final dx in [-bodyW * 0.2, bodyW * 0.2]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx + dx, footY),
            width: s * 0.14,
            height: s * 0.07,
          ),
          Radius.circular(s * 0.035),
        ),
        Paint()..color = const Color(0xFF2E2E48),
      );
    }

    // Tiny desk pad.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, footY + s * 0.05),
          width: bodyW * 0.42,
          height: s * 0.05,
        ),
        Radius.circular(s * 0.02),
      ),
      Paint()..color = AppColors.primary.withOpacity(0.5),
    );
  }

  void _drawCuteAntenna(
    Canvas canvas,
    double x,
    double y,
    double s,
    double tilt,
  ) {
    final tip = Offset(x + math.sin(tilt) * s * 0.1, y - s * 0.11);
    final base = Offset(x, y);

    canvas.drawLine(
      base,
      tip,
      Paint()
        ..color = Colors.white.withOpacity(0.35)
        ..strokeWidth = s * 0.024
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(
      tip,
      s * 0.038,
      Paint()..color = accent.withOpacity(online ? 0.95 : 0.4),
    );
    canvas.drawCircle(
      tip + Offset(s * 0.012, -s * 0.012),
      s * 0.012,
      Paint()..color = Colors.white.withOpacity(0.7),
    );
  }

  void _drawBlush(Canvas canvas, RRect screen, double s) {
    final blushPaint = Paint()..color = _blush.withOpacity(0.38);
    for (final dx in [-screen.width * 0.28, screen.width * 0.28]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(screen.center.dx + dx, screen.center.dy + s * 0.06),
          width: s * 0.11,
          height: s * 0.06,
        ),
        blushPaint,
      );
    }
  }

  void _drawFace(Canvas canvas, RRect screen, double s) {
    if (!online) {
      _drawSleepyLine(
        canvas,
        Offset(screen.left + screen.width * 0.32, screen.center.dy),
        s * 0.05,
        false,
      );
      _drawSleepyLine(
        canvas,
        Offset(screen.left + screen.width * 0.68, screen.center.dy),
        s * 0.05,
        false,
      );
      return;
    }

    switch (eyeStyle) {
      case CubeRobotEyeStyle.happy:
        _drawHappyArcEye(
          canvas,
          Offset(screen.left + screen.width * 0.3, screen.center.dy - s * 0.01),
          s * 0.065,
          isLeft: true,
        );
        _drawHappyArcEye(
          canvas,
          Offset(screen.left + screen.width * 0.7, screen.center.dy - s * 0.01),
          s * 0.065,
          isLeft: false,
        );
        _drawSmile(canvas, screen, s, big: true);
      case CubeRobotEyeStyle.sleepy:
        _drawSleepyLine(
          canvas,
          Offset(screen.left + screen.width * 0.32, screen.center.dy),
          s * 0.055,
          true,
        );
        _drawSleepyLine(
          canvas,
          Offset(screen.left + screen.width * 0.68, screen.center.dy),
          s * 0.055,
          true,
        );
        _drawSmile(canvas, screen, s, big: false);
      case CubeRobotEyeStyle.focused:
        _drawRoundEye(
          canvas,
          Offset(screen.left + screen.width * 0.32, screen.center.dy - s * 0.02),
          s * 0.082,
          pupilScale: 0.55,
        );
        _drawRoundEye(
          canvas,
          Offset(screen.left + screen.width * 0.68, screen.center.dy - s * 0.02),
          s * 0.082,
          pupilScale: 0.55,
        );
        _drawSmile(canvas, screen, s, big: false);
      case CubeRobotEyeStyle.normal:
        _drawRoundEye(
          canvas,
          Offset(screen.left + screen.width * 0.32, screen.center.dy),
          s * 0.092,
          pupilScale: 0.42,
        );
        _drawRoundEye(
          canvas,
          Offset(screen.left + screen.width * 0.68, screen.center.dy),
          s * 0.092,
          pupilScale: 0.42,
        );
        _drawSmile(canvas, screen, s, big: false);
    }
  }

  void _drawRoundEye(
    Canvas canvas,
    Offset center,
    double radius, {
    required double pupilScale,
  }) {
    canvas.drawCircle(
      center,
      radius * 1.35,
      Paint()
        ..color = _eyeGlow.withOpacity(0.22 + glow * 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [_eyeCore, _eyeMid, _eyeGlow.withOpacity(0.85)],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    final pupilR = radius * pupilScale;
    canvas.drawCircle(
      center + Offset(0, radius * 0.08),
      pupilR,
      Paint()..color = const Color(0xFF1A2A3A).withOpacity(0.75),
    );

    canvas.drawCircle(
      center + Offset(-radius * 0.28, -radius * 0.32),
      radius * 0.28,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      center + Offset(radius * 0.2, -radius * 0.15),
      radius * 0.12,
      Paint()..color = Colors.white.withOpacity(0.85),
    );
  }

  void _drawHappyArcEye(
    Canvas canvas,
    Offset center,
    double radius, {
    required bool isLeft,
  }) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(
      rect,
      isLeft ? math.pi * 0.15 : math.pi * 0.7,
      math.pi * 0.55,
      false,
      Paint()
        ..color = _eyeGlow
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.55
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawSleepyLine(Canvas canvas, Offset center, double halfW, bool lit) {
    final path = Path()
      ..moveTo(center.dx - halfW, center.dy)
      ..quadraticBezierTo(
        center.dx,
        center.dy + (lit ? halfW * 0.35 : halfW * 0.15),
        center.dx + halfW,
        center.dy,
      );
    canvas.drawPath(
      path,
      Paint()
        ..color = lit ? _eyeGlow.withOpacity(0.85) : Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = halfW * 0.45
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawSmile(Canvas canvas, RRect screen, double s, {required bool big}) {
    final lift = big ? s * 0.14 : s * 0.11;
    final width = big ? 0.28 : 0.22;

    final smile = Path()
      ..moveTo(
        screen.center.dx - screen.width * width,
        screen.center.dy + lift,
      )
      ..quadraticBezierTo(
        screen.center.dx,
        screen.center.dy + lift + (big ? s * 0.08 : s * 0.05),
        screen.center.dx + screen.width * width,
        screen.center.dy + lift,
      );

    canvas.drawPath(
      smile,
      Paint()
        ..color = _eyeGlow.withOpacity(big ? 0.7 : 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * (big ? 0.022 : 0.016)
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CubeRobotPainter oldDelegate) =>
      oldDelegate.online != online ||
      oldDelegate.glow != glow ||
      oldDelegate.accent != accent ||
      oldDelegate.eyeStyle != eyeStyle;
}
