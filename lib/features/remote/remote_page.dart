import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ble/ble_constants.dart';
import '../../design/colors.dart';
import '../../design/components.dart';
import '../../design/decorations.dart';
import '../../providers.dart';
import 'dpad_widget.dart';

class RemotePage extends ConsumerStatefulWidget {
  const RemotePage({super.key});

  @override
  ConsumerState<RemotePage> createState() => _RemotePageState();
}

class _RemotePageState extends ConsumerState<RemotePage> {
  double _speed = 60;
  int _activePage = 0;

  static const _pageLabels = [
    '时钟',
    '加密',
    '天气',
    '行情',
    '表情',
  ];

  void _sendMotorCommand(String direction) {
    final repo = ref.read(deviceRepositoryProvider);
    repo.sendMotorCommand(direction, _speed.round());
  }

  void _stopMotor() {
    final repo = ref.read(deviceRepositoryProvider);
    repo.stopMotor();
  }

  void _switchPage(int pageId) {
    final repo = ref.read(deviceRepositoryProvider);
    repo.switchPage(pageId);
    setState(() => _activePage = pageId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppMeshBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AppPageHeader(
                  title: '遥控',
                  subtitle: '电机方向与设备页面切换',
                ),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionLabel(text: '电机控制', centered: true),
                      const SizedBox(height: 16),
                      Center(
                        child: DpadWidget(
                          onForward: () =>
                              _sendMotorCommand(MotorDirections.forward),
                          onBackward: () =>
                              _sendMotorCommand(MotorDirections.backward),
                          onLeft: () =>
                              _sendMotorCommand(MotorDirections.left),
                          onRight: () =>
                              _sendMotorCommand(MotorDirections.right),
                          onStop: _stopMotor,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const SectionLabel(text: '速度'),
                          Text(
                            '${_speed.round()}%',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: AppColors.accent,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _SpeedMeter(value: _speed),
                      const SizedBox(height: 4),
                      Slider(
                        value: _speed,
                        min: 0,
                        max: 100,
                        divisions: 10,
                        onChanged: (v) => setState(() => _speed = v),
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: AppColors.divider),
                      const SizedBox(height: 16),
                      const SectionLabel(text: '页面切换', centered: true),
                      const SizedBox(height: 10),
                      Row(
                        children: List.generate(_pageLabels.length, (index) {
                          final isActive = _activePage == index;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                left: index == 0 ? 0 : 3,
                                right: index == _pageLabels.length - 1 ? 0 : 3,
                              ),
                              child: _PageChip(
                                label: _pageLabels[index],
                                active: isActive,
                                onTap: () => _switchPage(index),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ],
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
    final filled = (value / 10).round().clamp(0, 10);

    return Row(
      children: List.generate(10, (index) {
        final active = index < filled;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: index == 0 ? 0 : 3),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                gradient: active
                    ? const LinearGradient(
                        colors: [AppColors.accent, AppColors.accentLight],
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

class _PageChip extends StatelessWidget {
  const _PageChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: active ? AppColors.primary : AppColors.borderSubtle,
            ),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? Colors.white : AppColors.textSecondary,
              fontSize: 11,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
