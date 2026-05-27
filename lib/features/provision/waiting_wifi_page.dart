import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ble/ble_constants.dart';
import '../../domain/models/device_status.dart';
import '../../domain/models/wifi_status.dart';
import '../../providers.dart';
import '../device/device_home_page.dart';
import '../device/device_status_card.dart';

class WaitingWifiPage extends ConsumerStatefulWidget {
  const WaitingWifiPage({super.key, required this.ssid});

  final String ssid;

  @override
  ConsumerState<WaitingWifiPage> createState() => _WaitingWifiPageState();
}

class _WaitingWifiPageState extends ConsumerState<WaitingWifiPage> {
  DeviceStatus? _status;
  String? _statusText;
  bool _failed = false;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _poll();
    _pollTimer = Timer.periodic(BleTimeouts.wifiConnectPoll, (_) => _pollOnce());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _poll() async {
    final deadline = DateTime.now().add(BleTimeouts.wifiConnectMax);
    while (DateTime.now().isBefore(deadline) && mounted) {
      final done = await _pollOnce();
      if (done) return;
      await Future.delayed(BleTimeouts.wifiConnectPoll);
    }
    if (mounted) {
      setState(() {
        _failed = true;
        _statusText = '连接超时，请检查密码或信号后重试';
      });
    }
  }

  Future<bool> _pollOnce() async {
    final repo = ref.read(deviceRepositoryProvider);
    try {
      final status = await repo.getDeviceStatus();
      if (!mounted) return false;
      setState(() {
        _status = status;
        if (status != null) {
          _statusText = 'WiFi: ${status.wifiLabel} · ${status.stateLabel}';
          if (status.configSubLabel != null) {
            _statusText = '${_statusText!} · ${status.configSubLabel}';
          }
        }
      });

      if (status != null && status.wifiPhase == WifiPhase.failed) {
        setState(() {
          _failed = true;
          _statusText = '设备报告 WiFi 连接失败';
        });
        return true;
      }

      if (status != null && status.wifiConnected) {
        await Future.delayed(const Duration(milliseconds: 400));
        if (!mounted) return true;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => DeviceHomePage(ipAddress: status.ipAddress),
          ),
        );
        return true;
      }
    } catch (e) {
      if (mounted) setState(() => _statusText = '查询状态: $e');
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('等待 WiFi')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (!_failed)
            const Center(child: CircularProgressIndicator())
          else
            const Center(
              child: Icon(Icons.error_outline, size: 48, color: Colors.orange),
            ),
          const SizedBox(height: 24),
          Text('正在连接 ${widget.ssid}', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(_statusText ?? '', textAlign: TextAlign.center),
          if (_status != null) ...[
            const SizedBox(height: 16),
            DeviceStatusCard(status: _status!),
          ],
          if (_failed) ...[
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('返回重新配网'),
            ),
          ],
        ],
      ),
    );
  }
}
