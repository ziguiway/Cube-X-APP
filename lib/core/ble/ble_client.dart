import 'dart:async';
import 'dart:convert';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../domain/models/ble_response.dart';
import 'ble_command.dart';
import 'ble_constants.dart';

bool acceptOkOrFail(BleResponse response) =>
    response is BleOk || response is BleFail;

bool acceptDataOrFail(BleResponse response) =>
    response is BleData || response is BleFail;

class BleClient {
  BluetoothDevice? _device;
  BluetoothCharacteristic? _characteristic;
  StreamSubscription<List<int>>? _notifySub;
  final _responseController = StreamController<String>.broadcast();

  Future<void> _commandChain = Future<void>.value();

  BluetoothDevice? get device => _device;
  bool get isConnected => _device != null && _characteristic != null;

  Stream<String> get responses => _responseController.stream;

  static bool matchesCubeX(ScanResult result) {
    final name = result.device.platformName;
    if (name.contains(BleUuids.deviceNamePrefix)) {
      return true;
    }
    return result.advertisementData.serviceUuids.contains(BleUuids.service);
  }

  Future<void> connect(BluetoothDevice device) async {
    await disconnect();
    _device = device;
    await device.connect(timeout: const Duration(seconds: 15));
    final services = await device.discoverServices();
    BluetoothCharacteristic? target;
    for (final s in services) {
      if (s.uuid != BleUuids.service) continue;
      for (final c in s.characteristics) {
        if (c.uuid == BleUuids.characteristic) {
          target = c;
          break;
        }
      }
    }
    if (target == null) {
      await device.disconnect();
      _device = null;
      throw StateError('未找到 Cube-X BLE 特征值');
    }
    _characteristic = target;
    await target.setNotifyValue(true);
    _notifySub = target.lastValueStream.listen((data) {
      if (data.isEmpty) return;
      final text = utf8.decode(data).trim();
      if (text.isNotEmpty) {
        _responseController.add(text);
      }
    });
  }

  Future<void> disconnect() async {
    await _notifySub?.cancel();
    _notifySub = null;
    _characteristic = null;
    final d = _device;
    _device = null;
    if (d != null) {
      try {
        await d.disconnect();
      } catch (_) {}
    }
  }

  Future<BleResponse> sendCommand(
    String command, {
    bool Function(BleResponse response)? accept,
  }) {
    final run = _sendCommandOnce(command, accept: accept);
    _commandChain = _commandChain.then((_) => run);
    return run;
  }

  Future<void> _drainStaleNotifications() async {
    final sub = responses.listen((_) {});
    await Future.delayed(const Duration(milliseconds: 80));
    await sub.cancel();
  }

  Future<BleResponse> _sendCommandOnce(
    String command, {
    bool Function(BleResponse response)? accept,
  }) async {
    final char = _characteristic;
    if (char == null) {
      throw StateError('未连接设备');
    }

    final matches = accept ?? (_) => true;

    await _drainStaleNotifications();

    final completer = Completer<BleResponse>();
    late StreamSubscription<String> sub;
    sub = responses.listen((raw) {
      final parsed = BleCommand.parseResponse(raw);
      if (!matches(parsed)) {
        return;
      }
      if (!completer.isCompleted) {
        completer.complete(parsed);
        unawaited(sub.cancel());
      }
    });

    await char.write(utf8.encode(command), withoutResponse: false);

    try {
      return await completer.future.timeout(BleTimeouts.command);
    } on TimeoutException {
      await sub.cancel();
      return const BleFail('timeout');
    }
  }
}
