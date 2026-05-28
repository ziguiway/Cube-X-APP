import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design/colors.dart';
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
      unawaited(_goHome());
    }
  }

  Future<void> _goHome() async {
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
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!_failed)
                  const SizedBox(
                    width: 64,
                    height: 64,
                    child: CircularProgressIndicator(
                      strokeWidth: 4,
                      color: AppColors.accent,
                    ),
                  )
                else
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.accent,
                  ),
                const SizedBox(height: 32),
                Text(
                  '正在连接 ${widget.ssid}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  _statusText ?? '等待设备连接 WiFi…',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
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
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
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
    );
  }
}
