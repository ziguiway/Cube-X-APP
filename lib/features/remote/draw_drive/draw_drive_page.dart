import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/path/path_executor.dart';
import '../../../core/path/path_sampler.dart';
import '../../../design/colors.dart';
import '../../../design/decorations.dart';
import '../../../design/soft_companion_widgets.dart';
import '../../../domain/models/path_point.dart';
import '../../../providers.dart';
import 'draw_canvas.dart';

enum DrawMode { realtime, batch }

class DrawDrivePage extends ConsumerStatefulWidget {
  const DrawDrivePage({super.key});

  @override
  ConsumerState<DrawDrivePage> createState() => _DrawDrivePageState();
}

class _DrawDrivePageState extends ConsumerState<DrawDrivePage> {
  final List<Offset> _rawPoints = [];
  List<PathPoint> _sampledPoints = [];

  DrawMode _mode = DrawMode.realtime;
  double _speed = 60;
  double _sampleSpacing = 12;
  bool _showSettings = false;

  PathExecutor? _executor;
  int _executedCount = 0;
  bool _isExecuting = false;
  double _heading = 0;

  @override
  void dispose() {
    _executor?.cancel();
    super.dispose();
  }

  // ===== 绘制事件 =====

  void _onPanStart(Offset pos) {
    if (_isExecuting && _mode == DrawMode.batch) return;
    _rawPoints.clear();
    _sampledPoints.clear();
    _executedCount = 0;
    _rawPoints.add(pos);
    _sampledPoints.add(PathPoint(position: pos, heading: 0));
    setState(() {});
  }

  void _onPanUpdate(Offset pos) {
    if (_isExecuting && _mode == DrawMode.batch) return;
    final last = _rawPoints.last;
    if ((pos - last).distance < 2) return;
    _rawPoints.add(pos);

    final lastSample = _sampledPoints.last.position;
    if ((pos - lastSample).distance >= _sampleSpacing) {
      final heading = atan2(
        pos.dy - lastSample.dy,
        pos.dx - lastSample.dx,
      );
      final pt = PathPoint(position: pos, heading: heading);
      _sampledPoints.add(pt);

      if (_mode == DrawMode.realtime) {
        _executeRealtimeStep(pt);
      }
    }
    setState(() {});
  }

  void _onPanEnd() {
    if (_mode == DrawMode.realtime && _isExecuting) {
      _executor?.cancel();
      ref.read(deviceRepositoryProvider).stopMotor();
      _isExecuting = false;
    }
    setState(() {});
  }

  // ===== 实时模式 =====

  Future<void> _executeRealtimeStep(PathPoint newPoint) async {
    if (_sampledPoints.length < 2) return;
    final repo = ref.read(deviceRepositoryProvider);
    if (!repo.isConnected) return;

    final prev = _sampledPoints[_sampledPoints.length - 2];
    final result = realtimeStep(
      prev,
      newPoint,
      _heading,
      speed: _speed.round(),
    );
    _heading = result.newHeading;

    _isExecuting = true;
    for (final cmd in result.commands) {
      if (cmd.isStop) {
        await repo.stopMotor();
      } else {
        await repo.sendMotorCommand(cmd.direction, _speed.round());
        await Future<void>.delayed(Duration(milliseconds: cmd.durationMs));
        await repo.stopMotor();
      }
    }
    _executedCount = _sampledPoints.length;
    if (mounted) setState(() {});
  }

  // ===== 批量模式 =====

  Future<void> _startBatchExecution() async {
    if (_sampledPoints.length < 2) return;
    final repo = ref.read(deviceRepositoryProvider);
    if (!repo.isConnected) {
      _showSnack('请先连接设备');
      return;
    }

    final commands = pathToMotorCommands(
      _sampledPoints,
      speed: _speed.round(),
    );

    setState(() {
      _isExecuting = true;
      _executedCount = 0;
    });

    _executor = PathExecutor(
      repository: repo,
      commands: commands,
      speed: _speed.round(),
      onProgress: (step, total) {
        if (!mounted) return;
        setState(() {
          _executedCount =
              (step / commands.length * _sampledPoints.length).round();
        });
      },
      onComplete: () {
        if (!mounted) return;
        setState(() {
          _isExecuting = false;
          _executedCount = _sampledPoints.length;
        });
        _showSnack('路径执行完成!');
      },
      onError: (err) {
        if (!mounted) return;
        setState(() => _isExecuting = false);
        _showSnack(err);
      },
    );

    await _executor!.execute();
  }

  void _stopExecution() {
    _executor?.cancel();
    ref.read(deviceRepositoryProvider).stopMotor();
    setState(() => _isExecuting = false);
  }

  void _clearCanvas() {
    _executor?.cancel();
    ref.read(deviceRepositoryProvider).stopMotor();
    _rawPoints.clear();
    _sampledPoints.clear();
    _executedCount = 0;
    _isExecuting = false;
    _heading = 0;
    setState(() {});
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
      );
  }

  // ===== 路径信息 =====

  double get _totalDistance {
    var d = 0.0;
    for (var i = 1; i < _sampledPoints.length; i++) {
      d += (_sampledPoints[i].position - _sampledPoints[i - 1].position)
          .distance;
    }
    return d;
  }

  int get _estimatedSeconds => (_sampledPoints.length * 0.3).round();

  @override
  Widget build(BuildContext context) {
    final hasPath = _sampledPoints.length >= 2;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppMeshBackground(
        child: SafeArea(
          child: Column(
            children: [
              // 顶部导航
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
                child: ScNavBar(
                  title: '画线驾驶',
                  trailing: ScStatusPill(
                    label: ref.watch(deviceRepositoryProvider).isConnected
                        ? '已连接'
                        : '未连接',
                    active: ref.watch(deviceRepositoryProvider).isConnected,
                  ),
                ),
              ),
              // 模式切换
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 2),
                child: _ModeSwitch(
                  mode: _mode,
                  onChanged: (m) {
                    if (_isExecuting) return;
                    setState(() {
                      _mode = m;
                      _clearCanvas();
                    });
                  },
                ),
              ),
              // 画布 — 占据大部分空间
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                  child: _buildCanvasCard(hasPath),
                ),
              ),
              // 底部操作栏
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
                child: _buildBottomBar(hasPath),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(bool hasPath) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 路径信息 + 设置按钮
        if (hasPath || _showSettings)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                if (hasPath) ...[
                  _miniStat('${_sampledPoints.length} 点'),
                  const SizedBox(width: 8),
                  _miniStat('${_totalDistance.round()} px'),
                  const SizedBox(width: 8),
                  _miniStat('~$_estimatedSeconds 秒'),
                ],
                const Spacer(),
                GestureDetector(
                  onTap: () => setState(() => _showSettings = !_showSettings),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _showSettings
                          ? AppColors.accent.withOpacity(0.15)
                          : AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _showSettings
                              ? Icons.keyboard_arrow_down
                              : Icons.tune,
                          size: 16,
                          color: _showSettings
                              ? AppColors.accent
                              : AppColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '设置',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _showSettings
                                ? AppColors.accent
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        // 可折叠设置面板
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          child: _showSettings ? _buildSettingsPanel() : const SizedBox.shrink(),
        ),
        // 按钮行
        _buildActions(hasPath),
      ],
    );
  }

  Widget _miniStat(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
      ),
    );
  }

  Widget _buildCanvasCard(bool hasPath) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFF8F3), Color(0xFFF5F0FF)],
                ),
              ),
            ),
            GestureDetector(
              onPanStart: (d) => _onPanStart(d.localPosition),
              onPanUpdate: (d) => _onPanUpdate(d.localPosition),
              onPanEnd: (_) => _onPanEnd(),
              child: DrawCanvas(
                rawPoints: _rawPoints,
                sampledPoints: _sampledPoints,
                executedCount: _executedCount,
                isLive: _mode == DrawMode.realtime && _isExecuting,
              ),
            ),
            if (!hasPath)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('✏️', style: TextStyle(fontSize: 32)),
                    const SizedBox(height: 8),
                    const Text(
                      '用手指画一条路径',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '机器人会沿着它走',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            if (_mode == DrawMode.realtime && _isExecuting)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        '跟笔中',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (_mode == DrawMode.batch && _isExecuting)
              Positioned(
                bottom: 10,
                left: 10,
                right: 10,
                child: _buildExecProgress(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildExecProgress() {
    final progress = _sampledPoints.isEmpty
        ? 0.0
        : _executedCount / _sampledPoints.length;
    final remaining =
        _estimatedSeconds - (_estimatedSeconds * progress).round();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.surfaceMuted,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.mint),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$_executedCount / ${_sampledPoints.length} 点',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                ),
              ),
              Text(
                '剩余 ~${remaining}s',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsPanel() {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 速度行
          Row(
            children: [
              const Text(
                '速度',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${_speed.round()}%',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 4,
                    activeTrackColor: AppColors.accent.withOpacity(0.35),
                    inactiveTrackColor: AppColors.textPrimary.withOpacity(0.1),
                    thumbColor: Colors.white,
                    overlayColor: AppColors.accent.withOpacity(0.08),
                    thumbShape: const _ThumbShape(),
                    overlayShape:
                        const RoundSliderOverlayShape(overlayRadius: 12),
                  ),
                  child: Slider(
                    value: _speed,
                    min: 10,
                    max: 100,
                    onChanged: (v) => setState(() => _speed = v),
                  ),
                ),
              ),
              _speedChip('慢', 30),
              const SizedBox(width: 4),
              _speedChip('中', 60),
              const SizedBox(width: 4),
              _speedChip('快', 100),
            ],
          ),
          const SizedBox(height: 6),
          // 采样间距行
          Row(
            children: [
              const Text(
                '间距',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: _spacingChip('密集', 5)),
              const SizedBox(width: 6),
              Expanded(child: _spacingChip('适中', 12)),
              const SizedBox(width: 6),
              Expanded(child: _spacingChip('稀疏', 25)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _speedChip(String label, double value) {
    final selected = (_speed - value).abs() < 1;
    return _PresetChip(
      label: label,
      selected: selected,
      onTap: () => setState(() => _speed = value),
    );
  }

  Widget _spacingChip(String label, double value) {
    final selected = (_sampleSpacing - value).abs() < 0.1;
    return _PresetChip(
      label: label,
      selected: selected,
      selectedColor: AppColors.lavender,
      onTap: () {
        setState(() => _sampleSpacing = value);
        if (_rawPoints.length >= 2) {
          _sampledPoints = resamplePath(_rawPoints, spacing: value);
          _executedCount = _executedCount.clamp(0, _sampledPoints.length);
        }
      },
    );
  }

  Widget _buildActions(bool hasPath) {
    final isRealtime = _mode == DrawMode.realtime;

    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            label: '清除',
            variant: _ButtonVariant.outlined,
            compact: true,
            onTap: _clearCanvas,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _isExecuting && !isRealtime
              ? _ActionButton(
                  label: '■ 停止',
                  variant: _ButtonVariant.danger,
                  compact: true,
                  onTap: _stopExecution,
                )
              : _ActionButton(
                  label: isRealtime ? '清除重画' : '▶ 开始',
                  variant: hasPath && !isRealtime
                      ? _ButtonVariant.filled
                      : _ButtonVariant.outlined,
                  compact: true,
                  onTap: isRealtime
                      ? _clearCanvas
                      : (hasPath ? _startBatchExecution : null),
                ),
        ),
      ],
    );
  }
}

// ===== 子组件 =====

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.mode, required this.onChanged});

  final DrawMode mode;
  final ValueChanged<DrawMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(100),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          _modeBtn('实时跟笔', DrawMode.realtime),
          _modeBtn('画完再走', DrawMode.batch),
        ],
      ),
    );
  }

  Widget _modeBtn(String label, DrawMode m) {
    final active = mode == m;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(m),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.textPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(100),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.textPrimary.withOpacity(0.15),
                      blurRadius: 8,
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: active ? Colors.white : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

enum _ButtonVariant { filled, outlined, danger }

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.variant,
    this.compact = false,
    this.onTap,
  });

  final String label;
  final _ButtonVariant variant;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isFilled = variant == _ButtonVariant.filled;
    final isDanger = variant == _ButtonVariant.danger;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: compact ? 11 : 15),
        decoration: BoxDecoration(
          gradient: isFilled || isDanger
              ? LinearGradient(
                  colors: isDanger
                      ? [const Color(0xFFFF4444), const Color(0xFFCC0000)]
                      : [AppColors.accent, AppColors.accentDeep],
                )
              : null,
          color: isFilled || isDanger ? null : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(100),
          border: isFilled || isDanger
              ? null
              : Border.all(color: AppColors.divider),
          boxShadow: isFilled
              ? [
                  BoxShadow(
                    color: AppColors.accent.withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : isDanger
                  ? [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: isFilled || isDanger ? Colors.white : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.selectedColor = AppColors.accent,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color selectedColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? selectedColor : AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ThumbShape extends SliderComponentShape {
  const _ThumbShape();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size(24, 24);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    canvas.drawCircle(center, 12, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      12,
      Paint()
        ..color = AppColors.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }
}
