import 'package:flutter/material.dart';

import '../../design/colors.dart';
import '../../design/decorations.dart';

/// Cross-shaped directional pad: up / down / left / right + center stop.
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
  static const _buttonSize = 52.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppDecorations.controllerWell,
      child: Column(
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
      ),
    );
  }
}

class _DpadButton extends StatelessWidget {
  const _DpadButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _PressablePadButton(
      size: DpadWidget._buttonSize,
      onTap: onTap,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primaryDeep,
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 28),
    );
  }
}

class _StopButton extends StatelessWidget {
  const _StopButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _PressablePadButton(
      size: DpadWidget._buttonSize,
      onTap: onTap,
      decoration: AppDecorations.accentGradient.copyWith(
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: const Text(
        '停',
        style: TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _PressablePadButton extends StatefulWidget {
  const _PressablePadButton({
    required this.size,
    required this.onTap,
    required this.decoration,
    required this.child,
  });

  final double size;
  final VoidCallback onTap;
  final BoxDecoration decoration;
  final Widget child;

  @override
  State<_PressablePadButton> createState() => _PressablePadButtonState();
}

class _PressablePadButtonState extends State<_PressablePadButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1,
        duration: const Duration(milliseconds: 100),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          width: widget.size,
          height: widget.size,
          decoration: widget.decoration,
          child: Center(child: widget.child),
        ),
      ),
    );
  }
}
