import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/colors.dart';

/// Cross-shaped directional pad: hold to drive, release to stop.
class DpadWidget extends StatelessWidget {
  const DpadWidget({
    super.key,
    required this.onForwardDown,
    required this.onBackwardDown,
    required this.onLeftDown,
    required this.onRightDown,
    required this.onDirectionUp,
    required this.onStop,
  });

  final VoidCallback onForwardDown;
  final VoidCallback onBackwardDown;
  final VoidCallback onLeftDown;
  final VoidCallback onRightDown;
  final VoidCallback onDirectionUp;
  final VoidCallback onStop;

  static const _gap = 8.0;
  static const _buttonSize = 58.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _buttonSize * 3 + _gap * 2,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _DpadButton(
            rotation: 0,
            label: '前',
            onPressDown: onForwardDown,
            onPressUp: onDirectionUp,
          ),
          const SizedBox(height: _gap),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _DpadButton(
                rotation: -math.pi / 2,
                label: '左',
                onPressDown: onLeftDown,
                onPressUp: onDirectionUp,
              ),
              const SizedBox(width: _gap),
              _StopButton(onTap: onStop),
              const SizedBox(width: _gap),
              _DpadButton(
                rotation: math.pi / 2,
                label: '右',
                onPressDown: onRightDown,
                onPressUp: onDirectionUp,
              ),
            ],
          ),
          const SizedBox(height: _gap),
          _DpadButton(
            rotation: math.pi,
            label: '后',
            onPressDown: onBackwardDown,
            onPressUp: onDirectionUp,
          ),
        ],
      ),
    );
  }
}

class _DpadButton extends StatelessWidget {
  const _DpadButton({
    required this.rotation,
    required this.label,
    required this.onPressDown,
    required this.onPressUp,
  });

  final double rotation;
  final String label;
  final VoidCallback onPressDown;
  final VoidCallback onPressUp;

  @override
  Widget build(BuildContext context) {
    return _PressablePadButton(
      size: DpadWidget._buttonSize,
      onPressDown: onPressDown,
      onPressUp: onPressUp,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.accent, AppColors.accentDeep],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withOpacity(0.28),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Transform.rotate(
            angle: rotation,
            child: const Text(
              '⌃',
              style: TextStyle(
                fontSize: 26,
                height: 1,
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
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
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.mint, AppColors.mintDeep],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.mint.withOpacity(0.4),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '■',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              height: 1,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '停',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _PressablePadButton extends StatefulWidget {
  const _PressablePadButton({
    required this.size,
    required this.decoration,
    required this.child,
    this.onTap,
    this.onPressDown,
    this.onPressUp,
  });

  final double size;
  final VoidCallback? onTap;
  final VoidCallback? onPressDown;
  final VoidCallback? onPressUp;
  final BoxDecoration decoration;
  final Widget child;

  @override
  State<_PressablePadButton> createState() => _PressablePadButtonState();
}

class _PressablePadButtonState extends State<_PressablePadButton> {
  bool _pressed = false;

  void _handleDown() {
    setState(() => _pressed = true);
    HapticFeedback.lightImpact();
    widget.onPressDown?.call();
  }

  void _handleUp() {
    if (!_pressed) return;
    setState(() => _pressed = false);
    widget.onPressUp?.call();
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final holdMode = widget.onPressDown != null;

    final child = AnimatedScale(
      scale: _pressed ? 0.92 : 1,
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        width: widget.size,
        height: widget.size,
        decoration: widget.decoration,
        child: Center(child: widget.child),
      ),
    );

    if (holdMode) {
      // Listener 比 GestureDetector 更稳，避免 ScrollView 抢走轻点/长按。
      return Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _handleDown(),
        onPointerUp: (_) => _handleUp(),
        onPointerCancel: (_) => _handleUp(),
        child: child,
      );
    }

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: _handleTap,
      child: child,
    );
  }
}
