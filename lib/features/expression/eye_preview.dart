import 'package:flutter/material.dart';

import '../../core/ble/ble_constants.dart';
import '../../design/colors.dart';
import '../../design/decorations.dart';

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

  Alignment _alignmentForGaze(Offset offset) {
    return Alignment(
      (offset.dx / 8).clamp(-1.0, 1.0),
      (offset.dy / 8).clamp(-1.0, 1.0),
    );
  }

  Offset get _gazeOffset => switch (eyePosition) {
        EyePositions.n => const Offset(0, -8),
        EyePositions.ne => const Offset(8, -8),
        EyePositions.e => const Offset(8, 0),
        EyePositions.se => const Offset(8, 8),
        EyePositions.s => const Offset(0, 8),
        EyePositions.sw => const Offset(-8, 8),
        EyePositions.w => const Offset(-8, 0),
        EyePositions.nw => const Offset(-8, -8),
        _ => Offset.zero,
      };

  @override
  Widget build(BuildContext context) {
    final gazeAlignment = _alignmentForGaze(_gazeOffset);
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
            const PixelGridOverlay(),
            Positioned(
              top: -30,
              left: -20,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent.withOpacity(0.12),
                ),
              ),
            ),
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildEye(isLeft: true, gazeAlignment: gazeAlignment),
                  const SizedBox(width: 48),
                  _buildEye(isLeft: false, gazeAlignment: gazeAlignment),
                ],
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: _LiveBadge(),
            ),
            Positioned(
              left: 10,
              bottom: 10,
              child: _MoodChip(label: moodLabel),
            ),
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

  Widget _buildEye({required bool isLeft, required Alignment gazeAlignment}) {
    final pupil = AnimatedAlign(
      alignment: gazeAlignment,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      child: _eyeCircle(8),
    );

    switch (mood) {
      case ExpressionMoods.happy:
        return Transform.translate(
          offset: const Offset(0, -6),
          child: Stack(
            alignment: Alignment.center,
            children: [_eyeCircle(18), pupil],
          ),
        );
      case ExpressionMoods.tired:
        return Stack(
          alignment: Alignment.center,
          children: [_eyeCircle(10), pupil],
        );
      case ExpressionMoods.angry:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.rotate(
              angle: isLeft ? -0.3 : 0.3,
              child: Container(
                width: 22,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withOpacity(0.5),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            Stack(
              alignment: Alignment.center,
              children: [_eyeCircle(16), pupil],
            ),
          ],
        );
      default:
        return Stack(
          alignment: Alignment.center,
          children: [_eyeCircle(16), pupil],
        );
    }
  }

  Widget _eyeCircle(double radius) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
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
                color: AppColors.success,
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
