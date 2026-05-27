import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ble/ble_constants.dart';
import '../../domain/models/ble_response.dart';
import '../../domain/models/device_status.dart';
import '../../providers.dart';
import '../provision/wifi_provision_page.dart';
import '../scan/scan_page.dart';
import '../settings/settings_page.dart';
import 'device_status_card.dart';

class DeviceHomePage extends ConsumerStatefulWidget {
  const DeviceHomePage({super.key, this.ipAddress});

  final String? ipAddress;

  @override
  ConsumerState<DeviceHomePage> createState() => _DeviceHomePageState();
}

class _DeviceHomePageState extends ConsumerState<DeviceHomePage> {
  DeviceStatus? _status;
  String? _lastCommandResult;
  Timer? _pollTimer;
  int? _highlightPageId;

  @override
  void initState() {
    super.initState();
    _refreshStatus();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) => _refreshStatus());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _refreshStatus() async {
    try {
      final status = await ref.read(deviceRepositoryProvider).getDeviceStatus();
      if (!mounted) return;
      setState(() {
        _status = status;
        if (status != null && status.pageId >= 0) {
          _highlightPageId = status.pageId;
        }
      });
    } catch (_) {}
  }

  Future<void> _switchPage(int pageId, String label) async {
    try {
      final res = await ref.read(deviceRepositoryProvider).switchPage(pageId);
      if (!mounted) return;
      final msg = switch (res) {
        BleOk(:final detail) =>
          detail != null ? '已切换到 $label，设备确认页 $detail' : '已切换到 $label',
        BleFail(:final reason) => '失败: $reason',
        BleData(:final payload) => '意外数据: $payload',
      };
      setState(() {
        _lastCommandResult = msg;
        _highlightPageId = pageId;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      await _refreshStatus();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('切页失败: $e')),
        );
      }
    }
  }

  Future<void> _disconnect() async {
    await ref.read(deviceRepositoryProvider).disconnect();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ScanPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final name =
        ref.watch(deviceRepositoryProvider).connectedDeviceName ?? 'Cube-X';

    return Scaffold(
      appBar: AppBar(
        title: const Text('设备控制'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshStatus,
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.bluetooth_connected, color: Colors.blue),
            title: Text(name),
            subtitle: Text(_status?.wifiLabel ?? '加载状态…'),
          ),
          if (_status != null) DeviceStatusCard(status: _status!),
          if (_lastCommandResult != null) ...[
            const SizedBox(height: 8),
            Text('最近命令: $_lastCommandResult',
                style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: 16),
          Text('切换屏幕', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _PageTile(
            icon: Icons.schedule,
            label: '时钟',
            selected: _highlightPageId == PageIds.time,
            onTap: () => _switchPage(PageIds.time, '时钟'),
          ),
          _PageTile(
            icon: Icons.currency_bitcoin,
            label: '加密货币',
            selected: _highlightPageId == PageIds.crypto,
            onTap: () => _switchPage(PageIds.crypto, '加密货币'),
          ),
          _PageTile(
            icon: Icons.cloud,
            label: '天气',
            selected: _highlightPageId == PageIds.weather,
            onTap: () => _switchPage(PageIds.weather, '天气'),
          ),
          _PageTile(
            icon: Icons.show_chart,
            label: '行情',
            selected: _highlightPageId == PageIds.market,
            onTap: () => _switchPage(PageIds.market, '行情'),
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const WifiProvisionPage()),
            ),
            child: const Text('重新配网'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _disconnect,
            child: const Text('断开蓝牙'),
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
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: selected ? Theme.of(context).colorScheme.primaryContainer : null,
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: selected
            ? const Icon(Icons.check_circle, color: Colors.green)
            : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
