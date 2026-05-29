import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/connection/connection_notifier.dart';
import '../../design/colors.dart';
import '../../design/decorations.dart';
import '../../domain/models/wifi_status.dart';
import '../../providers.dart';

class WaitingPage extends ConsumerStatefulWidget {
  const WaitingPage({super.key, required this.ssid});

  final String ssid;

  @override
  ConsumerState<WaitingPage> createState() => _WaitingPageState();
}

class _WaitingPageState extends ConsumerState<WaitingPage> {
  String? _statusText;
  bool _failed = false;
  Timer? _pollTimer;
  StreamSubscription<WifiStatus>? _notifySub;
  static const _pollInterval = Duration(seconds: 2);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notifySub = ref.read(deviceRepositoryProvider).watchWifiStatus().listen(
        _onWifiStatus,
        onError: (_) {},
      );
      _pollTimer = Timer.periodic(_pollInterval, (_) => _pollOnce());
      _pollOnce();
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _notifySub?.cancel();
    super.dispose();
  }

  void _onWifiStatus(WifiStatus status) {
    if (!mounted) return;
    setState(() => _statusText = status.label);

    if (status.phase == WifiPhase.failed) {
      setState(() {
        _failed = true;
        _statusText = '设备报告 WiFi 连接失败';
      });
      _pollTimer?.cancel();
      return;
    }

    if (status.connected) {
      _pollTimer?.cancel();
      unawaited(_confirmReadyAndGoHome());
    }
  }

  /// 配网完成后确认 `mode=ready` 并持久化 isPaired。
  Future<void> _confirmReadyAndGoHome() async {
    final repo = ref.read(deviceRepositoryProvider);
    final deviceStatus = await repo.getDeviceStatus();
    final store = ref.read(devicePairingStoreProvider);
    final remoteId = repo.connectedRemoteId;

    if (deviceStatus?.isReadyMode == true && remoteId != null) {
      await store.markPaired(
        deviceId: remoteId,
        deviceName: repo.connectedDeviceName ?? store.deviceName,
        lastSsid: widget.ssid,
      );
      ref.read(connectionNotifierProvider.notifier).attachLinkMonitoring();
    }

    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    context.go('/');
  }

  Future<void> _pollOnce() async {
    final repo = ref.read(deviceRepositoryProvider);
    try {
      final status = await repo.getWifiStatus();
      _onWifiStatus(status);
    } catch (e) {
      if (mounted) setState(() => _statusText = '查询状态: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppMeshBackground(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!_failed)
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.accent.withOpacity(0.15),
                          width: 4,
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: AppColors.accent,
                        ),
                      ),
                    )
                  else
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: AppColors.accent,
                    ),
                  const SizedBox(height: 24),
                  Text(
                    'Cube 正在联网',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w900,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.ssid,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    _statusText ??
                        '别走开哦，大概 10–30 秒\n蓝牙要一直牵着～',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textMuted,
                      height: 1.45,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (_failed) ...[
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(100),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('返回重新配网'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
