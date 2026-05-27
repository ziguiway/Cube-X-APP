import 'package:flutter/material.dart';

import '../../core/ble/ble_constants.dart';
import '../../design/colors.dart';

/// Simplified eye visualization that reflects the current mood.
/// Uses two circles for eyes inside a rounded rectangle container.
class EyePreview extends StatelessWidget {
  const EyePreview({super.key, required this.mood});

  final String mood;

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
    switch (mood) {
      case ExpressionMoods.happy:
        // Upward arcs / happy eyes — smaller circles positioned higher
        return Transform.translate(
          offset: const Offset(0, -6),
          child: _eyeCircle(18),
        );
      case ExpressionMoods.tired:
        // Half-closed eyes — smaller circles
        return _eyeCircle(10);
      case ExpressionMoods.angry:
        // Angry eyes — angled eyebrows effect via row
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
            _eyeCircle(16),
          ],
        );
      default:
        // Default — two equal circles
        return _eyeCircle(16);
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
