import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/ble/ble_constants.dart';
import '../../design/decorations.dart';

/// Geometry aligned with Cube-X RoboEyes defaults (`FluxGarage_RoboEyes.h`, 128×64).
class _RoboEyesLayout {
  static const int screenWidth = 128;
  static const int screenHeight = 64;
  static const int eyeWidth = 36;
  static const int eyeHeight = 36;
  static const double borderRadius = 8;
  static const int spaceBetween = 10;

  static int get screenConstraintX =>
      screenWidth - eyeWidth - spaceBetween - eyeWidth;

  static int get screenConstraintY => screenHeight - eyeHeight;

  static double get defaultLeftX => screenConstraintX / 2;

  static double get defaultLeftY => screenConstraintY / 2;

  static ({double x, double y}) leftEyeTarget(String position) {
    final maxX = screenConstraintX.toDouble();
    final maxY = screenConstraintY.toDouble();
    return switch (position) {
      EyePositions.n => (x: maxX / 2, y: 0),
      EyePositions.ne => (x: maxX, y: 0),
      EyePositions.e => (x: maxX, y: maxY / 2),
      EyePositions.se => (x: maxX, y: maxY),
      EyePositions.s => (x: maxX / 2, y: maxY),
      EyePositions.sw => (x: 0, y: maxY),
      EyePositions.w => (x: 0, y: maxY / 2),
      EyePositions.nw => (x: 0, y: 0),
      _ => (x: maxX / 2, y: maxY / 2),
    };
  }
}

class _RoboEyesFrame {
  const _RoboEyesFrame({
    required this.leftX,
    required this.leftY,
    required this.rightX,
    required this.rightY,
    required this.leftW,
    required this.leftH,
    required this.rightW,
    required this.rightH,
    required this.radius,
    required this.tiredLid,
    required this.angryLid,
    required this.happyBottom,
    required this.tired,
    required this.angry,
    required this.happy,
  });

  final double leftX;
  final double leftY;
  final double rightX;
  final double rightY;
  final double leftW;
  final double leftH;
  final double rightW;
  final double rightH;
  final double radius;
  final double tiredLid;
  final double angryLid;
  final double happyBottom;
  final bool tired;
  final bool angry;
  final bool happy;
}

class _RoboEyesSimulator {
  static final _eyeW = _RoboEyesLayout.eyeWidth.toDouble();
  static final _eyeH = _RoboEyesLayout.eyeHeight.toDouble();
  static const _radius = _RoboEyesLayout.borderRadius;
  static final _space = _RoboEyesLayout.spaceBetween.toDouble();

  double eyeLx = _RoboEyesLayout.defaultLeftX;
  double eyeLy = _RoboEyesLayout.defaultLeftY;
  double eyeRx = _RoboEyesLayout.defaultLeftX + _eyeW + _space;
  double eyeRy = _RoboEyesLayout.defaultLeftY;
  double eyeLxNext = _RoboEyesLayout.defaultLeftX;
  double eyeLyNext = _RoboEyesLayout.defaultLeftY;

  double eyeLwidthCurrent = _eyeW;
  double eyeRwidthCurrent = _eyeW;
  double eyeLwidthNext = _eyeW;
  double eyeRwidthNext = _eyeW;
  double eyeLheightCurrent = _eyeH;
  double eyeRheightCurrent = _eyeH;
  double eyeLheightNext = _eyeH;
  double eyeRheightNext = _eyeH;

  double spaceBetweenCurrent = _space;
  double eyelidsTiredHeight = 0;
  double eyelidsTiredHeightNext = 0;
  double eyelidsAngryHeight = 0;
  double eyelidsAngryHeightNext = 0;
  double eyelidsHappyBottomOffset = 0;
  double eyelidsHappyBottomOffsetNext = 0;

  bool tired = false;
  bool angry = false;
  bool happy = false;
  bool eyeLOpen = true;
  bool eyeROpen = true;

  bool hFlicker = false;
  bool hFlickerAlternate = false;
  double hFlickerAmplitude = 0;
  bool vFlicker = false;
  bool vFlickerAlternate = false;
  double vFlickerAmplitude = 0;

  DateTime? _confusedUntil;
  DateTime? _laughUntil;

  bool get isAnimating =>
      hFlicker ||
      vFlicker ||
      eyeLheightCurrent < _eyeH - 0.5 ||
      eyeRheightCurrent < _eyeH - 0.5;

  void setMood(String mood) {
    tired = mood == ExpressionMoods.tired;
    angry = mood == ExpressionMoods.angry;
    happy = mood == ExpressionMoods.happy;
    _applyMoodLids();
  }

  void setPosition(String position) {
    final t = _RoboEyesLayout.leftEyeTarget(position);
    eyeLx = eyeLxNext = t.x;
    eyeLy = eyeLyNext = t.y;
    eyeRx = eyeLx + eyeLwidthCurrent + spaceBetweenCurrent;
    eyeRy = eyeLy;
  }

  void _applyMoodLids() {
    if (tired) {
      eyelidsTiredHeight = eyelidsTiredHeightNext = eyeLheightCurrent / 2;
      eyelidsAngryHeight = eyelidsAngryHeightNext = 0;
    } else if (angry) {
      eyelidsAngryHeight = eyelidsAngryHeightNext = eyeLheightCurrent / 2;
      eyelidsTiredHeight = eyelidsTiredHeightNext = 0;
    } else {
      eyelidsTiredHeight = eyelidsTiredHeightNext = 0;
      eyelidsAngryHeight = eyelidsAngryHeightNext = 0;
    }
    if (happy) {
      eyelidsHappyBottomOffset =
          eyelidsHappyBottomOffsetNext = eyeLheightCurrent / 2;
    } else {
      eyelidsHappyBottomOffset = eyelidsHappyBottomOffsetNext = 0;
    }
  }

  void blink() {
    eyeLheightNext = 1;
    eyeRheightNext = 1;
    eyeLOpen = true;
    eyeROpen = true;
  }

  void playConfused() {
    _confusedUntil = DateTime.now().add(const Duration(milliseconds: 500));
    hFlicker = true;
    hFlickerAmplitude = 20;
    hFlickerAlternate = false;
  }

  void playLaugh() {
    _laughUntil = DateTime.now().add(const Duration(milliseconds: 500));
    vFlicker = true;
    vFlickerAmplitude = 5;
    vFlickerAlternate = false;
  }

  _RoboEyesFrame snapshot() => _buildFrame(eyeLx, eyeLy, eyeRx, eyeRy);

  _RoboEyesFrame advance() {
    final now = DateTime.now();
    if (_confusedUntil != null && now.isAfter(_confusedUntil!)) {
      hFlicker = false;
      hFlickerAmplitude = 0;
      _confusedUntil = null;
    }
    if (_laughUntil != null && now.isAfter(_laughUntil!)) {
      vFlicker = false;
      vFlickerAmplitude = 0;
      _laughUntil = null;
    }

    if (eyeLOpen && eyeLheightCurrent <= 1) eyeLheightNext = _eyeH;
    if (eyeROpen && eyeRheightCurrent <= 1) eyeRheightNext = _eyeH;

    eyeLheightCurrent = (eyeLheightCurrent + eyeLheightNext) / 2;
    eyeRheightCurrent = (eyeRheightCurrent + eyeRheightNext) / 2;

    var drawLy = eyeLy + ((_eyeH - eyeLheightCurrent) / 2);
    var drawRy = eyeRy + ((_eyeH - eyeRheightCurrent) / 2);

    var drawLx = eyeLx;
    var drawRx = eyeRx;
    if (hFlicker) {
      final d = hFlickerAlternate ? hFlickerAmplitude : -hFlickerAmplitude;
      drawLx += d;
      drawRx += d;
      hFlickerAlternate = !hFlickerAlternate;
    }
    if (vFlicker) {
      final d = vFlickerAlternate ? vFlickerAmplitude : -vFlickerAmplitude;
      drawLy += d;
      drawRy += d;
      vFlickerAlternate = !vFlickerAlternate;
    }

    _applyMoodLids();

    return _buildFrame(
      drawLx,
      drawLy,
      drawRx,
      drawRy,
      leftH: eyeLheightCurrent,
      rightH: eyeRheightCurrent,
    );
  }

  _RoboEyesFrame _buildFrame(
    double leftX,
    double leftY,
    double rightX,
    double rightY, {
    double? leftH,
    double? rightH,
  }) {
    return _RoboEyesFrame(
      leftX: leftX,
      leftY: leftY,
      rightX: rightX,
      rightY: rightY,
      leftW: eyeLwidthCurrent,
      leftH: leftH ?? eyeLheightCurrent,
      rightW: eyeRwidthCurrent,
      rightH: rightH ?? eyeRheightCurrent,
      radius: _radius,
      tiredLid: eyelidsTiredHeight,
      angryLid: eyelidsAngryHeight,
      happyBottom: eyelidsHappyBottomOffset,
      tired: tired,
      angry: angry,
      happy: happy,
    );
  }
}

/// Animated frame matching firmware `drawEyes()` at ~30 FPS.
class _RoboEyesPainter extends CustomPainter {
  _RoboEyesPainter({required this.frame});

  final _RoboEyesFrame frame;

  @override
  void paint(Canvas canvas, Size size) {
    const bg = Color(0xFF000000);
    const eye = Color(0xFFFFFFFF);

    final scale = math.min(
      size.width / _RoboEyesLayout.screenWidth,
      size.height / _RoboEyesLayout.screenHeight,
    );
    final dx = (size.width - _RoboEyesLayout.screenWidth * scale) / 2;
    final dy = (size.height - _RoboEyesLayout.screenHeight * scale) / 2;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 128, 64), Paint()..color = bg);

    final eyePaint = Paint()..color = eye;
    final lidPaint = Paint()..color = bg;

    _drawEye(canvas, frame.leftX, frame.leftY, frame.leftW, frame.leftH,
        frame.radius, eyePaint);
    _drawEye(canvas, frame.rightX, frame.rightY, frame.rightW, frame.rightH,
        frame.radius, eyePaint);

    if (frame.tired && frame.tiredLid > 0.5) {
      _tiredLid(canvas, frame.leftX, frame.leftY, frame.leftW, frame.tiredLid,
          lidPaint, leftEye: true);
      _tiredLid(canvas, frame.rightX, frame.rightY, frame.rightW, frame.tiredLid,
          lidPaint, leftEye: false);
    }
    if (frame.angry && frame.angryLid > 0.5) {
      _angryLid(canvas, frame.leftX, frame.leftY, frame.leftW, frame.angryLid,
          lidPaint, leftEye: true);
      _angryLid(canvas, frame.rightX, frame.rightY, frame.rightW, frame.angryLid,
          lidPaint, leftEye: false);
    }
    if (frame.happy && frame.happyBottom > 0.5) {
      _happyLid(canvas, frame.leftX, frame.leftY, frame.leftW, frame.leftH,
          frame.happyBottom, frame.radius, lidPaint);
      _happyLid(canvas, frame.rightX, frame.rightY, frame.rightW, frame.rightH,
          frame.happyBottom, frame.radius, lidPaint);
    }
    canvas.restore();
  }

  void _drawEye(
    Canvas canvas,
    double x,
    double y,
    double w,
    double h,
    double r,
    Paint paint,
  ) {
    if (h < 1.5) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
      paint,
    );
  }

  void _tiredLid(
    Canvas canvas,
    double x,
    double y,
    double w,
    double lidH,
    Paint paint, {
    required bool leftEye,
  }) {
    final path = Path();
    if (leftEye) {
      path
        ..moveTo(x, y - 1)
        ..lineTo(x + w, y - 1)
        ..lineTo(x, y + lidH - 1);
    } else {
      path
        ..moveTo(x, y - 1)
        ..lineTo(x + w, y - 1)
        ..lineTo(x + w, y + lidH - 1);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _angryLid(
    Canvas canvas,
    double x,
    double y,
    double w,
    double lidH,
    Paint paint, {
    required bool leftEye,
  }) {
    final path = Path();
    if (leftEye) {
      path
        ..moveTo(x, y - 1)
        ..lineTo(x + w, y - 1)
        ..lineTo(x + w, y + lidH - 1);
    } else {
      path
        ..moveTo(x, y - 1)
        ..lineTo(x + w, y - 1)
        ..lineTo(x, y + lidH - 1);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _happyLid(
    Canvas canvas,
    double x,
    double y,
    double w,
    double h,
    double offset,
    double r,
    Paint paint,
  ) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 1, (y + h) - offset + 1, w + 2,
            _RoboEyesLayout.eyeHeight.toDouble()),
        Radius.circular(r),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _RoboEyesPainter old) => true;
}

class EyePreview extends StatefulWidget {
  const EyePreview({
    super.key,
    required this.mood,
    this.eyePosition = EyePositions.dflt,
    this.animationTick = 0,
    this.animationType,
  });

  final String mood;
  final String eyePosition;
  final int animationTick;
  final String? animationType;

  @override
  State<EyePreview> createState() => _EyePreviewState();
}

class _EyePreviewState extends State<EyePreview> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late final _RoboEyesSimulator _sim;
  late _RoboEyesFrame _frame;
  Duration _lastTick = Duration.zero;
  int _lastAnimationTick = 0;

  static const _moodLabels = {
    ExpressionMoods.happy: '开心',
    ExpressionMoods.dflt: '默认',
    ExpressionMoods.tired: '疲倦',
    ExpressionMoods.angry: '生气',
  };

  @override
  void initState() {
    super.initState();
    _sim = _RoboEyesSimulator();
    _sim.setMood(widget.mood);
    _sim.setPosition(widget.eyePosition);
    _frame = _sim.snapshot();
    _lastAnimationTick = widget.animationTick;
    _ticker = createTicker(_onTick);
  }

  void _startTickerIfNeeded() {
    if (!_ticker.isActive) {
      _lastTick = Duration.zero;
      _ticker.start();
    }
  }

  void _refreshStatic() {
    if (mounted) setState(() => _frame = _sim.snapshot());
  }

  @override
  void didUpdateWidget(covariant EyePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.mood != oldWidget.mood) {
      _sim.setMood(widget.mood);
      _refreshStatic();
    }
    if (widget.eyePosition != oldWidget.eyePosition) {
      _sim.setPosition(widget.eyePosition);
      _refreshStatic();
    }
    if (widget.animationTick != oldWidget.animationTick &&
        widget.animationTick != _lastAnimationTick) {
      _lastAnimationTick = widget.animationTick;
      _playAnimation(widget.animationType);
    }
  }

  void _playAnimation(String? type) {
    switch (type) {
      case ExpressionAnims.blink:
        _sim.blink();
      case ExpressionAnims.confused:
        _sim.playConfused();
      case ExpressionAnims.laugh:
        _sim.playLaugh();
      default:
        return;
    }
    _startTickerIfNeeded();
  }

  void _onTick(Duration elapsed) {
    if (_lastTick == Duration.zero) {
      _lastTick = elapsed;
      return;
    }
    if (elapsed - _lastTick < const Duration(milliseconds: 33)) return;
    _lastTick = elapsed;
    final next = _sim.advance();
    if (!mounted) return;
    setState(() => _frame = next);
    if (!_sim.isAnimating) _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final moodLabel = _moodLabels[widget.mood] ?? '默认';

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: AppDecorations.screenBezel,
      child: Container(
        height: 156,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _RoboEyesPainter(frame: _frame)),
            const PixelGridOverlay(),
            Positioned(top: 10, right: 10, child: _LiveBadge()),
            Positioned(left: 10, bottom: 10, child: _MoodChip(label: moodLabel)),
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
                color: Color(0xFF34C759),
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
