import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/connection/connection_notifier.dart';
import '../../core/permissions/ble_permissions.dart';
import '../../design/colors.dart';
import '../../design/decorations.dart';
import '../../design/soft_companion_widgets.dart';
import '../../providers.dart';

/// App 冷启动入口：已配对则 BLE 回连，未配对则进扫描页。
class BootstrapPage extends ConsumerStatefulWidget {
  const BootstrapPage({super.key});

  @override
  ConsumerState<BootstrapPage> createState() => _BootstrapPageState();
}

class _BootstrapPageState extends ConsumerState<BootstrapPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_bootstrap()));
  }

  Future<void> _bootstrap() async {
    final permOk = await BlePermissions.request();
    if (!mounted) return;
    if (!permOk) {
      context.go('/connect');
      return;
    }

    final store = ref.read(devicePairingStoreProvider);
    if (!store.isPaired) {
      context.go('/connect');
      return;
    }

    final conn = ref.read(connectionNotifierProvider.notifier);
    final ok = await conn.reconnectPairedDevice();
    if (!mounted) return;

    if (!ok) {
      context.go('/reconnect');
      return;
    }

    final status = ref.read(connectionNotifierProvider).deviceStatus;
    if (status?.isSetupMode == true) {
      context.go('/wifi-setup');
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppMeshBackground(
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CubeMascot(size: 88),
                const SizedBox(height: 24),
                const CircularProgressIndicator(color: AppColors.accent),
                const SizedBox(height: 16),
                Text(
                  ref.read(devicePairingStoreProvider).isPaired
                      ? '正在找回小伙伴…'
                      : '准备中…',
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
