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

  static const _gap = 6.0;
  static const _buttonSize = 48.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _DpadButton(
          icon: Icons.keyboard_arrow_up_rounded,
          onTap: onForward,
        ),
        const SizedBox(height: _gap),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DpadButton(
              icon: Icons.keyboard_arrow_left_rounded,
              onTap: onLeft,
            ),
            const SizedBox(width: _gap),
            _StopButton(onTap: onStop),
            const SizedBox(width: _gap),
            _DpadButton(
              icon: Icons.keyboard_arrow_right_rounded,
              onTap: onRight,
            ),
          ],
        ),
        const SizedBox(height: _gap),
        _DpadButton(
          icon: Icons.keyboard_arrow_down_rounded,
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
    return SizedBox(
      width: DpadWidget._buttonSize,
      height: DpadWidget._buttonSize,
      child: Material(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Center(
            child: Icon(icon, color: Colors.white, size: 26),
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
    return SizedBox(
      width: DpadWidget._buttonSize,
      height: DpadWidget._buttonSize,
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
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
