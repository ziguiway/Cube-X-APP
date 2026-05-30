import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/connection/connection_notifier.dart';
import '../../core/permissions/ble_permissions.dart';
import '../../design/colors.dart';
import '../../design/decorations.dart';
import '../../design/soft_companion_widgets.dart';
import '../../domain/models/scanned_device.dart';
import '../../providers.dart';

class ScanStepPage extends ConsumerStatefulWidget {
  const ScanStepPage({super.key});

  @override
  ConsumerState<ScanStepPage> createState() => _ScanStepPageState();
}

class _ScanStepPageState extends ConsumerState<ScanStepPage> {
  bool _permissionOk = false;
  bool _scanning = false;
  String? _error;
  List<ScannedDevice> _devices = [];
  StreamSubscription<List<ScannedDevice>>? _scanSub;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final ok = await BlePermissions.request();
    if (!mounted) return;
    setState(() {
      _permissionOk = ok;
      if (!ok) _error = BlePermissions.deniedMessage;
    });
    if (ok) _startScan();
  }

  void _startScan() {
    final repo = ref.read(deviceRepositoryProvider);
    unawaited(_scanSub?.cancel());
    setState(() {
      _scanning = true;
      _error = null;
      _devices = [];
    });
    _scanSub = repo.scanDevices().listen(
      (list) {
        if (mounted) setState(() => _devices = list);
      },
      onError: (e) {
        if (mounted) setState(() => _error = e.toString());
      },
      onDone: () {
        if (mounted) setState(() => _scanning = false);
      },
    );
  }

  @override
  void dispose() {
    unawaited(_scanSub?.cancel());
    super.dispose();
  }

  String _signalHint(int rssi) {
    if (rssi >= -60) return '信号不错哦';
    if (rssi >= -75) return '还可以';
    return '有点远呢';
  }

  Future<void> _onDeviceTap(ScannedDevice d) async {
    final repo = ref.read(deviceRepositoryProvider);
    setState(() {
      _scanning = false;
      _error = null;
    });
    await repo.stopScan();
    try {
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(color: AppColors.accent),
              SizedBox(width: 16),
              Text('正在抱抱…'),
            ],
          ),
        ),
      );
      await repo.connect(d);
      final conn = ref.read(connectionNotifierProvider.notifier);
      final status = await conn.completeHandshake();
      conn.attachLinkMonitoring();
      if (!mounted) return;
      Navigator.of(context).pop();
      if (status?.isSetupMode ?? true) {
        context.go('/wifi-setup');
      } else {
        context.go('/');
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        setState(() => _error = '连接失败: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppMeshBackground(
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),
              const CubeMascot(size: 80),
              const SizedBox(height: 16),
              const Text(
                '找到你的 Cube 啦',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '第 1 步 · 蓝牙配对',
                style: TextStyle(fontSize: 14, color: AppColors.textMuted),
              ),
              const ScConnectProgress(step: 1),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: AppColors.accent),
                    textAlign: TextAlign.center,
                  ),
                ),
              const ScSectionLabel(text: '附近的小伙伴'),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (!_permissionOk) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _error ?? '正在请求权限…',
                style: const TextStyle(color: AppColors.textMuted),
                textAlign: TextAlign.center,
              ),
              if (_error != null) ...[
                const SizedBox(height: 20),
                ScPrimaryButton(
                  label: '重试',
                  onPressed: _init,
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: BlePermissions.openSettingsIfNeeded,
                  child: const Text('打开系统设置'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    if (_devices.isEmpty) {
      return Center(
        child: Text(
          _scanning ? '正在四处张望… 👀' : '还没发现小伙伴，稍后再试',
          style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        ScGroupedList(
          children: [
            for (var i = 0; i < _devices.length; i++)
              ScListRow(
                label: _devices[i].name,
                subtitle: _signalHint(_devices[i].rssi),
                value: '抱抱它',
                valueColor: AppColors.accent,
                leading: const Text('🤖', style: TextStyle(fontSize: 18)),
                leadingBackground: AppColors.lavenderSoft,
                onTap: () => _onDeviceTap(_devices[i]),
                showDivider: i < _devices.length - 1,
              ),
          ],
        ),
      ],
    );
  }
}
