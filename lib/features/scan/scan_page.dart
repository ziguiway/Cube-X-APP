import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/permissions/ble_permissions.dart';
import '../../domain/models/scanned_device.dart';
import '../../providers.dart';
import '../provision/wifi_provision_page.dart';

class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key});

  @override
  ConsumerState<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<ScanPage> {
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
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('正在连接…'),
            ],
          ),
        ),
      );
      await repo.connect(d);
      if (!mounted) return;
      Navigator.of(context).pop();
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const WifiProvisionPage()),
      );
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
      appBar: AppBar(
        title: const Text('Cube-X'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _permissionOk ? _startScan : null,
          ),
        ],
      ),
      body: !_permissionOk
          ? Center(child: Text(_error ?? '正在请求权限…'))
          : Column(
              children: [
                if (_scanning)
                  const LinearProgressIndicator(minHeight: 2),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(_error!, style: const TextStyle(color: Colors.red)),
                  ),
                Expanded(
                  child: _devices.isEmpty
                      ? Center(
                          child: Text(_scanning ? '正在扫描 Cube-X…' : '未发现设备，点刷新重试'),
                        )
                      : ListView.builder(
                          itemCount: _devices.length,
                          itemBuilder: (_, i) {
                            final d = _devices[i];
                            return ListTile(
                              leading: const Icon(Icons.bluetooth),
                              title: Text(d.name),
                              subtitle: Text(d.id),
                              trailing: Text('${d.rssi} dBm'),
                              onTap: () => _onDeviceTap(d),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
