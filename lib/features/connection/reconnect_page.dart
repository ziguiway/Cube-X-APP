import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/connection/connection_notifier.dart';
import '../../design/colors.dart';
import '../../design/decorations.dart';
import '../../design/soft_companion_widgets.dart';

/// 已配对但暂时连不上 BLE 时的页面（不清 isPaired）。
class ReconnectPage extends ConsumerStatefulWidget {
  const ReconnectPage({super.key});

  @override
  ConsumerState<ReconnectPage> createState() => _ReconnectPageState();
}

class _ReconnectPageState extends ConsumerState<ReconnectPage> {
  bool _retrying = false;

  Future<void> _retry() async {
    setState(() => _retrying = true);
    final conn = ref.read(connectionNotifierProvider.notifier);
    final ok = await conn.manualRetry();
    if (!mounted) return;
    setState(() => _retrying = false);
    if (ok) {
      final status = ref.read(connectionNotifierProvider).deviceStatus;
      if (status?.isSetupMode == true) {
        context.go('/wifi-setup');
      } else {
        context.go('/');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final connState = ref.watch(connectionNotifierProvider);
    final hint = connState.lastError ?? '请靠近 Cube-X 并重试';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppMeshBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                const CubeMascot(size: 96),
                const SizedBox(height: 24),
                const Text(
                  '暂时联系不上',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textMuted, height: 1.5),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _retrying ? null : _retry,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                    child: Text(_retrying ? '连接中…' : '再试一次'),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => context.go('/connect'),
                  child: const Text('重新选择设备'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
