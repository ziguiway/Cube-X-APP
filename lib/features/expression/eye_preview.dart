import 'package:flutter/material.dart';

import '../../core/ble/ble_constants.dart';
import '../../design/colors.dart';

class EyePreview extends StatelessWidget {
  const EyePreview({
    super.key,
    required this.mood,
    this.eyePosition = EyePositions.dflt,
  });

  final String mood;
  final String eyePosition;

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
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildEye(isLeft: true),
            const SizedBox(width: 40),
            _buildEye(isLeft: false),
          ],
        ),
      ),
    );
  }

  Widget _buildEye({required bool isLeft}) {
    final pupil = Transform.translate(
      offset: _gazeOffset,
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
                width: 20,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(2),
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
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
    );
  }
}
