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

bool acceptScanWifiFirst(BleResponse response) => acceptOkOrFail(response);

class BleClient {
  static Future<void> ensureAdapterOn({
    Duration timeout = const Duration(seconds: 8),
  }) async {
    if (FlutterBluePlus.adapterStateNow == BluetoothAdapterState.on) {
      return;
    }

    final state = await FlutterBluePlus.adapterState
        .where((s) => s != BluetoothAdapterState.unknown)
        .first
        .timeout(timeout);

    if (state == BluetoothAdapterState.unauthorized) {
      throw StateError('蓝牙权限未授予');
    }
    if (state != BluetoothAdapterState.on) {
      throw StateError('请先打开手机蓝牙');
    }
  }

  BluetoothDevice? _device;
  BluetoothCharacteristic? _characteristic;
  StreamSubscription<List<int>>? _notifySub;
  final _responseController = StreamController<String>.broadcast();

  Future<void> _commandChain = Future<void>.value();

  BluetoothDevice? get device => _device;
  String? get connectedRemoteId => _device?.remoteId.str;
  bool get isConnected => _device != null && _characteristic != null;

  Stream<String> get responses => _responseController.stream;

  Stream<BleResponse> get parsedResponses =>
      responses.map(BleCommand.parseResponse);

  /// iOS 扫描阶段 [platformName] 常为空，名称在广播 [advName] 中。
  static String advertisedName(ScanResult result) {
    final fromPacket = result.advertisementData.advName;
    if (fromPacket.isNotEmpty) return fromPacket;

    final fromCache = result.device.advName;
    if (fromCache.isNotEmpty) return fromCache;

    final platform = result.device.platformName;
    if (platform.isNotEmpty) return platform;

    return '';
  }

  static bool _hasCubeService(ScanResult result) {
    final target = BleUuids.service.str.toLowerCase();
    return result.advertisementData.serviceUuids
        .any((uuid) => uuid.str.toLowerCase() == target);
  }

  static bool matchesCubeX(ScanResult result) {
    final name = advertisedName(result);
    if (name.contains(BleUuids.deviceNamePrefix)) {
      return true;
    }
    return _hasCubeService(result);
  }

  Future<void> connect(BluetoothDevice device) async {
    await disconnect();
    _device = device;
    await device.connect(timeout: const Duration(seconds: 15));
    await _discoverAndSubscribe();
  }

  /// 用缓存的 remoteId 直连（冷启动回连第一步）。
  Future<void> connectByRemoteId(String remoteId) async {
    await disconnect();
    final device = BluetoothDevice.fromId(remoteId);
    _device = device;
    await device.connect(timeout: BleTimeouts.directConnect);
    await _discoverAndSubscribe();
  }

  Future<void> _discoverAndSubscribe() async {
    final device = _device;
    if (device == null) {
      throw StateError('未连接设备');
    }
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
    // 必须先开 Notify，否则收不到任何回包。
    await target.setNotifyValue(true);
    _notifySub = target.lastValueStream.listen((data) {
      if (data.isEmpty) return;
      final text = utf8.decode(data).trim();
      if (text.isNotEmpty) {
        _responseController.add(text);
      }
    });
  }

  /// 监听系统层 BLE 断开，供自动回连使用。
  Stream<BluetoothConnectionState> watchConnectionState() {
    final d = _device;
    if (d == null) {
      return const Stream.empty();
    }
    return d.connectionState;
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
    Duration timeout = BleTimeouts.immediate,
  }) {
    final run = _sendCommandOnce(command, accept: accept, timeout: timeout);
    _commandChain = _commandChain.then((_) => run);
    return run;
  }

  Future<BleResponse> sendCommandSequence(
    String command, {
    required bool Function(BleResponse response) acceptFirst,
    required bool Function(BleResponse response) acceptNext,
    Duration firstTimeout = BleTimeouts.wifiScanFirst,
    Duration nextTimeout = BleTimeouts.wifiScanNext,
  }) {
    final run = _sendCommandSequenceOnce(
      command,
      acceptFirst: acceptFirst,
      acceptNext: acceptNext,
      firstTimeout: firstTimeout,
      nextTimeout: nextTimeout,
    );
    _commandChain = _commandChain.then((_) => run);
    return run;
  }

  Future<void> _drainStaleNotifications() async {
    final sub = responses.listen((_) {});
    await Future.delayed(const Duration(milliseconds: 80));
    await sub.cancel();
  }

  StreamSubscription<String> _listenForAccept(
    Completer<BleResponse> completer,
    bool Function(BleResponse response) accept,
  ) {
    return responses.listen((raw) {
      final parsed = BleCommand.parseResponse(raw);
      if (!accept(parsed)) {
        return;
      }
      if (!completer.isCompleted) {
        completer.complete(parsed);
      }
    });
  }

  Future<BleResponse> _sendCommandOnce(
    String command, {
    bool Function(BleResponse response)? accept,
    Duration timeout = BleTimeouts.immediate,
  }) async {
    final char = _characteristic;
    if (char == null) {
      throw StateError('未连接设备');
    }

    final matches = accept ?? (_) => true;

    await _drainStaleNotifications();

    final completer = Completer<BleResponse>();
    final sub = _listenForAccept(completer, matches);

    await char.write(utf8.encode(command), withoutResponse: false);

    try {
      return await completer.future.timeout(timeout);
    } on TimeoutException {
      await sub.cancel();
      return const BleFail('timeout');
    } finally {
      if (!completer.isCompleted) {
        await sub.cancel();
      } else {
        await sub.cancel();
      }
    }
  }

  Future<BleResponse> _sendCommandSequenceOnce(
    String command, {
    required bool Function(BleResponse response) acceptFirst,
    required bool Function(BleResponse response) acceptNext,
    required Duration firstTimeout,
    required Duration nextTimeout,
  }) async {
    final char = _characteristic;
    if (char == null) {
      throw StateError('未连接设备');
    }

    await _drainStaleNotifications();

    final firstCompleter = Completer<BleResponse>();
    final sub = _listenForAccept(firstCompleter, (r) {
      if (acceptFirst(r) || acceptNext(r)) return true;
      return false;
    });

    await char.write(utf8.encode(command), withoutResponse: false);

    BleResponse first;
    try {
      first = await firstCompleter.future.timeout(firstTimeout);
    } on TimeoutException {
      await sub.cancel();
      return const BleFail('timeout');
    }
    await sub.cancel();

    if (first is BleFail) {
      return first;
    }
    if (acceptNext(first)) {
      return first;
    }

    final secondCompleter = Completer<BleResponse>();
    final secondSub = _listenForAccept(secondCompleter, acceptNext);

    try {
      return await secondCompleter.future.timeout(nextTimeout);
    } on TimeoutException {
      await secondSub.cancel();
      return const BleFail('timeout');
    } finally {
      if (!secondCompleter.isCompleted) {
        await secondSub.cancel();
      } else {
        await secondSub.cancel();
      }
    }
  }
}
