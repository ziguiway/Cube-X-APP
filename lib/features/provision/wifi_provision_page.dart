import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/ble_response.dart';
import '../../domain/models/wifi_ap.dart';
import '../../domain/models/device_status.dart';
import '../../providers.dart';
import '../device/device_status_card.dart';
import 'waiting_wifi_page.dart';

class WifiProvisionPage extends ConsumerStatefulWidget {
  const WifiProvisionPage({super.key});

  @override
  ConsumerState<WifiProvisionPage> createState() => _WifiProvisionPageState();
}

class _WifiProvisionPageState extends ConsumerState<WifiProvisionPage> {
  final _passwordController = TextEditingController();
  final _manualSsidController = TextEditingController();
  List<WifiAp> _aps = [];
  WifiAp? _selected;
  bool _loading = true;
  bool _provisioning = false;
  String? _error;
  String? _scanResultMsg;
  DeviceStatus? _deviceStatus;

  @override
  void initState() {
    super.initState();
    _loadScan();
    _loadDeviceStatus();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _manualSsidController.dispose();
    super.dispose();
  }


  Future<void> _loadDeviceStatus() async {
    try {
      final status = await ref.read(deviceRepositoryProvider).getDeviceStatus();
      if (mounted) setState(() => _deviceStatus = status);
    } catch (_) {}
  }

  Future<void> _loadScan() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(deviceRepositoryProvider);
      final list = await repo.scanWifi();
      if (!mounted) return;
      setState(() {
        _aps = list;
        _loading = false;
        if (list.isNotEmpty) _selected = list.first;
        _scanResultMsg = list.isEmpty ? '未扫描到热点' : '扫描到 \${list.length} 个 WiFi';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '扫描 WiFi 失败: $e';
      });
    }
  }

  String get _ssid =>
      _manualSsidController.text.trim().isNotEmpty
          ? _manualSsidController.text.trim()
          : (_selected?.ssid ?? '');

  Future<void> _provision() async {
    final ssid = _ssid;
    final pass = _passwordController.text;
    if (ssid.isEmpty) {
      setState(() => _error = '请选择或输入 WiFi');
      return;
    }
    setState(() {
      _provisioning = true;
      _error = null;
    });
    try {
      final repo = ref.read(deviceRepositoryProvider);
      final res = await repo.provisionWifi(ssid, pass);
      if (!mounted) return;
      if (res is BleOk) {
        setState(() => _scanResultMsg = 'SET_WIFI 成功，设备正在连接…');
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => WaitingWifiPage(ssid: ssid)),
        );
      } else if (res is BleFail) {
        setState(() => _error = res.reason);
        _scanResultMsg = '配网命令失败';
      } else if (res is BleData) {
        setState(() => _error = '收到意外数据: ${res.payload}');
      } else {
        setState(() => _error = '未知响应');
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _provisioning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WiFi 配网')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '已连接: ${ref.read(deviceRepositoryProvider).connectedDeviceName ?? "Cube-X"}',
            style: Theme.of(context).textTheme.titleSmall,
          ),

          if (_deviceStatus != null) ...[
            const SizedBox(height: 8),
            DeviceStatusCard(status: _deviceStatus!),
          ],
          if (_scanResultMsg != null) ...[
            const SizedBox(height: 8),
            Text(_scanResultMsg!, style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _manualSsidController,
            decoration: const InputDecoration(
              labelText: '手动输入 SSID',
              hintText: '隐藏网络可在此填写',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_aps.isEmpty)
            Text(_error ?? '未扫描到 WiFi，可手动输入 SSID')
          else
            ..._aps.map(
              (ap) => RadioListTile<WifiAp>(
                title: Text(ap.ssid),
                subtitle: Text('${ap.rssi} dBm'),
                value: ap,
                groupValue: _selected,
                onChanged: (v) => setState(() => _selected = v),
              ),
            ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'WiFi 密码',
              border: OutlineInputBorder(),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _provisioning ? null : _provision,
            child: _provisioning
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('开始配网'),
          ),
          TextButton(
            onPressed: _loading ? null : _loadScan,
            child: const Text('重新扫描 WiFi'),
          ),
        ],
      ),
    );
  }
}
