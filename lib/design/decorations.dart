import 'package:flutter/material.dart';

import 'colors.dart';

/// Atmospheric page backdrop with soft mesh blobs.
class AppMeshBackground extends StatelessWidget {
  const AppMeshBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(color: AppColors.background),
        ),
        Positioned(
          top: -30,
          right: -50,
          child: _blob(const Color(0x73FFC8B4), 180),
        ),
        Positioned(
          bottom: 100,
          left: -30,
          child: _blob(AppColors.lavender.withOpacity(0.3), 140),
        ),
        child,
      ],
    );
  }

  Widget _blob(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: size * 0.45,
            spreadRadius: size * 0.08,
          ),
        ],
      ),
    );
  }
}

/// Shared card / panel decoration tokens.
class AppDecorations {
  AppDecorations._();

  static const cardRadius = 24.0;
  static const listRadius = 28.0;

  static BoxDecoration card({
    Color? color,
    bool elevated = true,
    Border? border,
    double? radius,
  }) {
    final r = radius ?? cardRadius;
    return BoxDecoration(
      color: color ?? AppColors.cardBackground,
      borderRadius: BorderRadius.circular(r),
      border: border,
      boxShadow: elevated
          ? [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ]
          : null,
    );
  }

  static BoxDecoration listGroup = card(elevated: true, radius: listRadius);

  static BoxDecoration heroPanel = BoxDecoration(
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFFFFFFF),
        Color(0xFFFFF8F4),
      ],
    ),
    borderRadius: BorderRadius.circular(32),
    boxShadow: [
      BoxShadow(
        color: AppColors.shadow,
        blurRadius: 32,
        offset: const Offset(0, 8),
      ),
    ],
  );

  static BoxDecoration accentGradient = const BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        AppColors.accent,
        AppColors.accentDeep,
      ],
    ),
    borderRadius: BorderRadius.all(Radius.circular(100)),
  );

  static BoxDecoration controllerWell = const BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xFFFFF5F0),
        AppColors.background,
      ],
    ),
    borderRadius: BorderRadius.all(Radius.circular(24)),
  );

  /// Cube LED screen bezel (expression preview).
  static BoxDecoration screenBezel = BoxDecoration(
    color: const Color(0xFF0D0D14),
    borderRadius: BorderRadius.circular(22),
    border: Border.all(
      color: Colors.white.withOpacity(0.08),
      width: 1.5,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.35),
        blurRadius: 20,
        offset: const Offset(0, 8),
      ),
    ],
  );

  static BoxDecoration screenPanel = BoxDecoration(
    gradient: const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xFF22223A),
        AppColors.primaryDeep,
      ],
    ),
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: Colors.white.withOpacity(0.06)),
  );
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const step = 24.0;
    final paint = Paint()
      ..color = AppColors.primary.withOpacity(0.04)
      ..strokeWidth = 1;

    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PixelGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const step = 8.0;
    final paint = Paint()..color = Colors.white.withOpacity(0.04);

    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// LED pixel grid overlay for screen previews.
class PixelGridOverlay extends StatelessWidget {
  const PixelGridOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(painter: _PixelGridPainter()),
    );
  }
}
