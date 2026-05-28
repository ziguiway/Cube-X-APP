import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ble/ble_constants.dart';
import '../../design/colors.dart';
import '../../design/components.dart';
import '../../design/decorations.dart';
import '../../design/soft_companion_widgets.dart';
import '../../providers.dart';
import 'dpad_widget.dart';

class RemotePage extends ConsumerStatefulWidget {
  const RemotePage({super.key});

  @override
  ConsumerState<RemotePage> createState() => _RemotePageState();
}

class _RemotePageState extends ConsumerState<RemotePage> {
  static const _motorKeepAliveInterval = Duration(milliseconds: 800);
  /// 轻点也要有明显位移，短于此时长的按压会延迟发 STOP。
  static const _minTapRunDuration = Duration(milliseconds: 400);

  double _speed = 60;
  int _activePage = 0;
  Timer? _motorKeepAliveTimer;
  String? _heldDirection;
  DateTime? _directionPressTime;
  int _motorStopGeneration = 0;

  static const _pages = [
    _PageOption(id: 0, label: '时钟', icon: Icons.schedule_rounded),
    _PageOption(id: 1, label: '加密', icon: Icons.currency_bitcoin_rounded),
    _PageOption(id: 2, label: '天气', icon: Icons.cloud_rounded),
    _PageOption(id: 3, label: '行情', icon: Icons.trending_up_rounded),
    _PageOption(
      id: 4,
      label: '表情',
      icon: Icons.sentiment_satisfied_alt_rounded,
    ),
  ];

  @override
  void dispose() {
    _motorStopGeneration++;
    _motorKeepAliveTimer?.cancel();
    super.dispose();
  }

  void _sendMotorCommand(String direction) {
    final repo = ref.read(deviceRepositoryProvider);
    repo.sendMotorCommand(direction, _speed.round());
  }

  void _stopMotor() {
    final repo = ref.read(deviceRepositoryProvider);
    repo.stopMotor();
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
    final repo = ref.read(deviceRepositoryProvider);
    repo.switchPage(pageId);
    setState(() => _activePage = pageId);
  }

  void _setSpeedPreset(double value) {
    setState(() => _speed = value);
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(deviceRepositoryProvider);
    final isConnected = repo.isConnected;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppMeshBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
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
                _DisplayPagesCard(
                  pages: _pages,
                  activePage: _activePage,
                  onSelect: _switchPage,
                ),
                const SizedBox(height: 12),
                _DriveControlCard(
                  enabled: isConnected,
                  speed: _speed,
                  onSpeedChanged: (v) => setState(() => _speed = v),
                  onSpeedPreset: _setSpeedPreset,
                  onForwardDown: () =>
                      _onDirectionDown(MotorDirections.forward),
                  onBackwardDown: () =>
                      _onDirectionDown(MotorDirections.backward),
                  onLeftDown: () => _onDirectionDown(MotorDirections.left),
                  onRightDown: () => _onDirectionDown(MotorDirections.right),
                  onDirectionUp: _onDirectionUp,
                  onStop: _onEmergencyStop,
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
    required this.icon,
  });

  final int id;
  final String label;
  final IconData icon;
}

class _DriveControlCard extends StatelessWidget {
  const _DriveControlCard({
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

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionLabel(text: '跑多快', accent: true),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$percent',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                      height: 0.95,
                      letterSpacing: -1.5,
                    ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 6),
                child: Text(
                  '%',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              const Spacer(),
              ..._presets.map((preset) {
                final selected = (speed - preset.value).abs() < 1;
                return Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: _SpeedPresetChip(
                    label: preset.label,
                    selected: selected,
                    onTap: () => onSpeedPreset(preset.value),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 14),
          _SpeedMeter(value: speed),
          const SizedBox(height: 6),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6,
              activeTrackColor: AppColors.accent,
              inactiveTrackColor: AppColors.sliderTrack,
              thumbColor: AppColors.accent,
              overlayColor: AppColors.accent.withOpacity(0.12),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            ),
            child: Slider(
              value: speed,
              min: 0,
              max: 100,
              divisions: 20,
              onChanged: onSpeedChanged,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Divider(height: 1, color: AppColors.divider),
          ),
          Row(
            children: [
              const SectionLabel(text: '动动身子', accent: true),
              const Spacer(),
              if (!enabled)
                Text(
                  '连接设备后可用',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Opacity(
            opacity: enabled ? 1 : 0.45,
            child: IgnorePointer(
              ignoring: !enabled,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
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
          const SizedBox(height: 12),
          Text(
            '按住方向键就会一直走，松手就停啦',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                  height: 1.35,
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
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? AppColors.textPrimary : AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _SpeedMeter extends StatelessWidget {
  const _SpeedMeter({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final filled = (value / 5).round().clamp(0, 20);

    return Row(
      children: List.generate(20, (index) {
        final active = index < filled;
        final isPeak = index >= 16 && active;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: index == 0 ? 0 : 2),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              height: isPeak ? 10 : 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: active
                    ? LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: isPeak
                            ? [AppColors.accent, AppColors.accentLight]
                            : [
                                AppColors.primary.withOpacity(0.85),
                                AppColors.primary,
                              ],
                      )
                    : null,
                color: active ? null : AppColors.sliderTrack,
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _DisplayPagesCard extends StatelessWidget {
  const _DisplayPagesCard({
    required this.pages,
    required this.activePage,
    required this.onSelect,
  });

  final List<_PageOption> pages;
  final int activePage;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionLabel(text: '换一换屏幕', accent: true),
          const SizedBox(height: 6),
          Text(
            'Cube 脸上想显示什么？',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                  height: 1.35,
                ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 10.0;
              const columns = 3;
              final tileWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: pages.map((page) {
                  return SizedBox(
                    width: tileWidth,
                    child: _PageTile(
                      icon: page.icon,
                      label: page.label,
                      active: activePage == page.id,
                      onTap: () => onSelect(page.id),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PageTile extends StatelessWidget {
  const _PageTile({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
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
              Icon(
                icon,
                size: 22,
                color: active ? Colors.white : AppColors.textSecondary,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  color: active ? Colors.white : AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              if (active) ...[
                const SizedBox(height: 6),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withOpacity(0.6),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
