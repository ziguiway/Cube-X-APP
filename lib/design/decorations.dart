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
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.background,
                AppColors.backgroundWarm,
              ],
            ),
          ),
        ),
        Positioned(
          top: -80,
          right: -40,
          child: _blob(AppColors.accent.withOpacity(0.14), 220),
        ),
        Positioned(
          top: 120,
          left: -60,
          child: _blob(AppColors.primary.withOpacity(0.08), 180),
        ),
        Positioned(
          bottom: 140,
          right: -30,
          child: _blob(AppColors.primary.withOpacity(0.06), 160),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _DotGridPainter()),
          ),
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

  static const cardRadius = 20.0;

  static BoxDecoration card({
    Color? color,
    bool elevated = true,
    Border? border,
  }) {
    return BoxDecoration(
      color: color ?? AppColors.cardBackground,
      borderRadius: BorderRadius.circular(cardRadius),
      border: border ??
          Border.all(
            color: AppColors.borderSubtle,
            width: 1,
          ),
      boxShadow: elevated
          ? [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.06),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ]
          : null,
    );
  }

  static BoxDecoration heroPanel = BoxDecoration(
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        AppColors.primary,
        AppColors.primaryDeep,
      ],
    ),
    borderRadius: BorderRadius.circular(cardRadius),
    boxShadow: [
      BoxShadow(
        color: AppColors.primary.withOpacity(0.35),
        blurRadius: 28,
        offset: const Offset(0, 12),
      ),
    ],
  );

  static BoxDecoration accentGradient = const BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        AppColors.accent,
        AppColors.accentLight,
      ],
    ),
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );

  static BoxDecoration controllerWell = BoxDecoration(
    color: AppColors.surfaceMuted,
    borderRadius: BorderRadius.circular(24),
    border: Border.all(color: AppColors.borderSubtle),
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
