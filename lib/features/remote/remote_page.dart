import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ble/ble_constants.dart';
import '../../design/colors.dart';
import '../../design/decorations.dart';
import '../../design/soft_companion_widgets.dart';
import '../../providers.dart';
import '../settings/explore_settings.dart';
import 'dpad_widget.dart';
import 'draw_drive/draw_drive_page.dart';

class RemotePage extends ConsumerStatefulWidget {
  const RemotePage({super.key});

  @override
  ConsumerState<RemotePage> createState() => _RemotePageState();
}

class _RemotePageState extends ConsumerState<RemotePage> {
  static const _motorKeepAliveInterval = Duration(milliseconds: 800);
  static const _minTapRunDuration = Duration(milliseconds: 400);

  double _speed = 60;
  int _activePage = 0;
  Timer? _motorKeepAliveTimer;
  String? _heldDirection;
  DateTime? _directionPressTime;
  int _motorStopGeneration = 0;

  static const _pages = [
    _PageOption(id: 0, label: '时钟', emoji: '🕐'),
    _PageOption(id: 1, label: '加密', emoji: '₿'),
    _PageOption(id: 2, label: '天气', emoji: '☁️'),
    _PageOption(id: 3, label: '行情', emoji: '📈'),
    _PageOption(id: 4, label: '表情', emoji: '😊'),
  ];

  @override
  void dispose() {
    _motorStopGeneration++;
    _motorKeepAliveTimer?.cancel();
    super.dispose();
  }

  void _sendMotorCommand(String direction) {
    ref
        .read(deviceRepositoryProvider)
        .sendMotorCommand(direction, _speed.round());
  }

  void _stopMotor() {
    ref.read(deviceRepositoryProvider).stopMotor();
  }

  void _onDirectionDown(String direction) {
    _motorStopGeneration++;
    _motorKeepAliveTimer?.cancel();
    _directionPressTime = DateTime.now();
    _heldDirection = direction;
    _sendMotorCommand(direction);
    _motorKeepAliveTimer = Timer.periodic(_motorKeepAliveInterval, (_) {
      final held = _heldDirection;
      if (held != null) _sendMotorCommand(held);
    });
  }

  void _onDirectionUp() {
    _motorKeepAliveTimer?.cancel();
    _motorKeepAliveTimer = null;
    _heldDirection = null;

    final pressStarted = _directionPressTime;
    _directionPressTime = null;
    final elapsed = pressStarted != null
        ? DateTime.now().difference(pressStarted)
        : Duration.zero;
    final wait = _minTapRunDuration - elapsed;
    final gen = ++_motorStopGeneration;

    void stopIfStillReleased() {
      if (gen == _motorStopGeneration && _heldDirection == null) {
        _stopMotor();
      }
    }

    if (wait > Duration.zero) {
      Future.delayed(wait, stopIfStillReleased);
    } else {
      stopIfStillReleased();
    }
  }

  void _onEmergencyStop() => _onDirectionUp();

  void _switchPage(int pageId) {
    ref.read(deviceRepositoryProvider).switchPage(pageId);
    setState(() => _activePage = pageId);
  }

  @override
  Widget build(BuildContext context) {
    final isConnected = ref.watch(deviceRepositoryProvider).isConnected;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppMeshBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ScPageHeader(
                  title: '遥控',
                  subtitle: '帮它换屏、动动身子',
                  trailing: ScStatusPill(
                    label: isConnected ? '已连接' : '未连接',
                    active: isConnected,
                  ),
                ),
                _ScreenPickerCard(
                  pages: _pages,
                  activePage: _activePage,
                  onSelect: _switchPage,
                ),
                const SizedBox(height: 14),
                _MotionCard(
                  enabled: isConnected,
                  speed: _speed,
                  onSpeedChanged: (v) => setState(() => _speed = v),
                  onSpeedPreset: (v) => setState(() => _speed = v),
                  onForwardDown: () =>
                      _onDirectionDown(MotorDirections.forward),
                  onBackwardDown: () =>
                      _onDirectionDown(MotorDirections.backward),
                  onLeftDown: () => _onDirectionDown(MotorDirections.left),
                  onRightDown: () => _onDirectionDown(MotorDirections.right),
                  onDirectionUp: _onDirectionUp,
                  onStop: _onEmergencyStop,
                ),
                const SizedBox(height: 14),
                _DrawDriveCard(
                  enabled: isConnected,
                  onOpen: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const DrawDrivePage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                _ExploreCard(
                  enabled: isConnected,
                  isExploreOn:
                      ref.watch(connectionNotifierProvider).isExploreMode,
                  onToggle: (on) => ref
                      .read(connectionNotifierProvider.notifier)
                      .toggleExplore(on),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PageOption {
  const _PageOption({
    required this.id,
    required this.label,
    required this.emoji,
  });

  final int id;
  final String label;
  final String emoji;
}

class _ScreenPickerCard extends StatelessWidget {
  const _ScreenPickerCard({
    required this.pages,
    required this.activePage,
    required this.onSelect,
  });

  final List<_PageOption> pages;
  final int activePage;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return ScSoftCard(
      title: '换一换屏幕',
      subtitle: 'Cube 脸上想显示什么？',
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const spacing = 10.0;
          const columns = 3;
          final tileWidth =
              (constraints.maxWidth - spacing * (columns - 1)) / columns;

          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              for (final page in pages)
                SizedBox(
                  width: tileWidth,
                  child: _PageTile(
                    emoji: page.emoji,
                    label: page.label,
                    active: activePage == page.id,
                    onTap: () => onSelect(page.id),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _PageTile extends StatelessWidget {
  const _PageTile({
    required this.emoji,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          decoration: BoxDecoration(
            gradient: active
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.accent, AppColors.accentDeep],
                  )
                : null,
            color: active ? null : AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(20),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.accent.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 22, height: 1.1)),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: active ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MotionCard extends StatelessWidget {
  const _MotionCard({
    required this.enabled,
    required this.speed,
    required this.onSpeedChanged,
    required this.onSpeedPreset,
    required this.onForwardDown,
    required this.onBackwardDown,
    required this.onLeftDown,
    required this.onRightDown,
    required this.onDirectionUp,
    required this.onStop,
  });

  final bool enabled;
  final double speed;
  final ValueChanged<double> onSpeedChanged;
  final ValueChanged<double> onSpeedPreset;
  final VoidCallback onForwardDown;
  final VoidCallback onBackwardDown;
  final VoidCallback onLeftDown;
  final VoidCallback onRightDown;
  final VoidCallback onDirectionUp;
  final VoidCallback onStop;

  static const _presets = [
    (label: '慢吞吞', value: 30.0),
    (label: '刚刚好', value: 60.0),
    (label: '冲冲冲', value: 100.0),
  ];

  @override
  Widget build(BuildContext context) {
    final percent = speed.round();

    return ScSoftCard(
      title: '跑多快',
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final stacked = constraints.maxWidth < 340;
              final numberRow = Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$percent',
                    style: const TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      height: 0.95,
                      letterSpacing: -2,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 4, bottom: 6),
                    child: Text(
                      '%',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ],
              );

              final presets = Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.end,
                children: _presets.map((preset) {
                  final selected = (speed - preset.value).abs() < 1;
                  return _SpeedPresetChip(
                    label: preset.label,
                    selected: selected,
                    onTap: () => onSpeedPreset(preset.value),
                  );
                }).toList(),
              );

              if (stacked) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    numberRow,
                    const SizedBox(height: 12),
                    presets,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  numberRow,
                  const Spacer(),
                  Flexible(child: presets),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6,
              activeTrackColor: AppColors.accent.withOpacity(0.35),
              inactiveTrackColor: AppColors.textPrimary.withOpacity(0.1),
              thumbColor: Colors.white,
              overlayColor: AppColors.accent.withOpacity(0.08),
              thumbShape: const _CoralThumbShape(),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            ),
            child: Slider(
              value: speed,
              min: 0,
              max: 100,
              onChanged: onSpeedChanged,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1, color: AppColors.divider),
          ),
          Row(
            children: [
              const Text(
                '动动身子',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppColors.accent,
                ),
              ),
              const Spacer(),
              if (!enabled)
                const Text(
                  '连接设备后可用',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
            ],
          ),
          const SizedBox(height: 14),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: enabled ? 1 : 0.42,
            child: IgnorePointer(
              ignoring: !enabled,
              child: Container(
                margin: const EdgeInsets.only(top: 2),
                padding:
                    const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
                decoration: AppDecorations.controllerWell,
                child: Center(
                  child: DpadWidget(
                    onForwardDown: onForwardDown,
                    onBackwardDown: onBackwardDown,
                    onLeftDown: onLeftDown,
                    onRightDown: onRightDown,
                    onDirectionUp: onDirectionUp,
                    onStop: onStop,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            '按住方向键就会一直走，松手就停啦',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeedPresetChip extends StatelessWidget {
  const _SpeedPresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(100),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.textPrimary : AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _CoralThumbShape extends SliderComponentShape {
  const _CoralThumbShape();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(26, 26);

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
    canvas.drawCircle(
      center,
      13,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5),
    );
    canvas.drawCircle(
      center,
      13,
      Paint()
        ..color = AppColors.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawCircle(
      center + const Offset(0, 2),
      10,
      Paint()..color = AppColors.accent.withOpacity(0.12),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({
    required this.enabled,
    required this.isExploreOn,
    required this.onToggle,
  });

  final bool enabled;
  final bool isExploreOn;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    return ScSoftCard(
      title: '自由探索',
      subtitle: '让它自己溜达溜达，到处看看',
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: enabled ? 1 : 0.42,
            child: IgnorePointer(
              ignoring: !enabled,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isExploreOn ? '探索中…' : '待机中',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: isExploreOn
                                ? AppColors.accent
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isExploreOn ? '它会自己走动和做表情哦' : '打开后它自己溜达',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  _ExploreToggle(
                    isOn: isExploreOn,
                    onChanged: onToggle,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ExploreSettings(),
                  ),
                );
              },
              icon: const Icon(Icons.tune_rounded, size: 18),
              label: const Text('调整探索参数'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.accent,
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreToggle extends StatelessWidget {
  const _ExploreToggle({
    required this.isOn,
    required this.onChanged,
  });

  final bool isOn;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!isOn),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        width: 56,
        height: 32,
        padding: EdgeInsets.all(isOn ? 3 : 3),
        decoration: BoxDecoration(
          gradient: isOn
              ? const LinearGradient(
                  colors: [AppColors.accent, AppColors.accentDeep],
                )
              : null,
          color: isOn ? null : AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(100),
          boxShadow: isOn
              ? [
                  BoxShadow(
                    color: AppColors.accent.withOpacity(0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawDriveCard extends StatelessWidget {
  const _DrawDriveCard({
    required this.enabled,
    required this.onOpen,
  });

  final bool enabled;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return ScSoftCard(
      title: '画线驾驶',
      subtitle: '画一条路，它跟着走',
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: enabled ? 1 : 0.42,
        child: IgnorePointer(
          ignoring: !enabled,
          child: Column(
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '在画布上自由画路径',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '支持实时跟笔和画完再走两种模式',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Center(
                child: TextButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.edit_road_rounded, size: 18),
                  label: const Text('开始画'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
