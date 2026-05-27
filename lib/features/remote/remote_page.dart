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
  double _speed = 50;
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel(text: '电机控制'),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  children: [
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
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Text(
                          '速度',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Slider(
                            value: _speed,
                            min: 0,
                            max: 100,
                            divisions: 10,
                            activeColor: AppColors.accent,
                            onChanged: (v) => setState(() => _speed = v),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${_speed.round()}',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Divider(color: AppColors.divider),
              const SizedBox(height: 24),
              const SectionLabel(text: '页面切换'),
              const SizedBox(height: 12),
              AppCard(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(_pageLabels.length, (index) {
                    final isActive = _activePage == index;
                    return SizedBox(
                      width: 64,
                      height: 40,
                      child: Material(
                        color: isActive
                            ? AppColors.accent
                            : AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => _switchPage(index),
                          child: Center(
                            child: Text(
                              _pageLabels[index],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
