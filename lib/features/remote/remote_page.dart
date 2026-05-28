import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ble/ble_constants.dart';
import '../../design/colors.dart';
import '../../design/components.dart';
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
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionLabel(text: '电机控制', centered: true),
                const SizedBox(height: 14),
                Center(
                  child: DpadWidget(
                    onForward: () =>
                        _sendMotorCommand(MotorDirections.forward),
                    onBackward: () =>
                        _sendMotorCommand(MotorDirections.backward),
                    onLeft: () => _sendMotorCommand(MotorDirections.left),
                    onRight: () => _sendMotorCommand(MotorDirections.right),
                    onStop: _stopMotor,
                  ),
                ),
                const SizedBox(height: 16),
                const SectionLabel(text: '速度', centered: true),
                const SizedBox(height: 8),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 8,
                    activeTrackColor: AppColors.accent,
                    inactiveTrackColor: AppColors.sliderTrack,
                    thumbColor: AppColors.accent,
                    overlayColor: AppColors.accent.withOpacity(0.12),
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 8),
                    overlayShape:
                        const RoundSliderOverlayShape(overlayRadius: 16),
                  ),
                  child: Slider(
                    value: _speed,
                    min: 0,
                    max: 100,
                    divisions: 10,
                    onChanged: (v) => setState(() => _speed = v),
                  ),
                ),
                const SizedBox(height: 8),
                const Divider(height: 1, color: AppColors.divider),
                const SizedBox(height: 12),
                const SectionLabel(text: '页面切换', centered: true),
                const SizedBox(height: 8),
                Row(
                  children: List.generate(_pageLabels.length, (index) {
                    final isActive = _activePage == index;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: index == 0 ? 0 : 2,
                          right: index == _pageLabels.length - 1 ? 0 : 2,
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
        ),
      ),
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
      color: active ? AppColors.primary : AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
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
