import 'package:flutter/material.dart';

import '../../design/colors.dart';

/// A cross-shaped directional pad with 5 buttons:
/// Up, Down, Left, Right, and Stop (center).
class DpadWidget extends StatelessWidget {
  const DpadWidget({
    super.key,
    required this.onForward,
    required this.onBackward,
    required this.onLeft,
    required this.onRight,
    required this.onStop,
  });

  final VoidCallback onForward;
  final VoidCallback onBackward;
  final VoidCallback onLeft;
  final VoidCallback onRight;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    // Cross layout:
    //       [Up]
    // [Left][Stop][Right]
    //       [Down]
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _DpadButton(
          icon: Icons.keyboard_arrow_up,
          onTap: onForward,
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DpadButton(
              icon: Icons.keyboard_arrow_left,
              onTap: onLeft,
            ),
            _StopButton(onTap: onStop),
            _DpadButton(
              icon: Icons.keyboard_arrow_right,
              onTap: onRight,
            ),
          ],
        ),
        _DpadButton(
          icon: Icons.keyboard_arrow_down,
          onTap: onBackward,
        ),
      ],
    );
  }
}

class _DpadButton extends StatelessWidget {
  const _DpadButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: SizedBox(
        width: 56,
        height: 56,
        child: Material(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Center(
              child: Icon(icon, color: Colors.white, size: 28),
            ),
          ),
        ),
      ),
    );
  }
}

class _StopButton extends StatelessWidget {
  const _StopButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: SizedBox(
        width: 56,
        height: 56,
        child: Material(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: const Center(
              child: Text(
                '停',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
