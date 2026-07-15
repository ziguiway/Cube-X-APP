import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../core/ble/ble_client.dart';
import '../core/ble/ble_command.dart';
import '../core/ble/ble_constants.dart';
import '../domain/models/ble_response.dart';
import '../domain/models/carousel_config.dart';
import '../domain/models/explore_config.dart';
import '../domain/models/scanned_device.dart';
import '../domain/models/wifi_ap.dart';
import '../domain/models/device_status.dart';
import '../domain/models/wifi_status.dart';
import '../domain/repositories/device_repository.dart';

class CubeDeviceRepository implements DeviceRepository {
  CubeDeviceRepository(this._ble);

  final BleClient _ble;
  String? _deviceName;
  String? _connectedWifiSsid;

  @override
  bool get isConnected => _ble.isConnected;

  @override
  String? get connectedRemoteId => _ble.connectedRemoteId;

  @override
  String? get connectedDeviceName => _deviceName;

  @override
  String? get connectedWifiSsid => _connectedWifiSsid;

  WifiStatus _enrichWifi(WifiStatus wifi) => WifiStatus(
        phase: wifi.phase,
        ipAddress: wifi.ipAddress,
        ssid: wifi.ssid ?? _connectedWifiSsid,
      );

  @override
  Stream<List<ScannedDevice>> scanDevices({
    Duration timeout = const Duration(seconds: 8),
  }) {
    final controller = StreamController<List<ScannedDevice>>();
    final map = <String, ScannedDevice>{};
    StreamSubscription<List<ScanResult>>? sub;

    Future<void> start() async {
      try {
        await BleClient.ensureAdapterOn();
        await FlutterBluePlus.stopScan();
        sub = FlutterBluePlus.scanResults.listen((results) {
          for (final r in results) {
            if (!BleClient.matchesCubeX(r)) continue;
            final name = BleClient.advertisedName(r);
            final id = r.device.remoteId.str;
            map[id] = ScannedDevice(
              device: r.device,
              name: name.isNotEmpty ? name : 'Cube-X',
              rssi: r.rssi,
            );
          }
          controller.add(
              map.values.toList()..sort((a, b) => b.rssi.compareTo(a.rssi)));
        });
        await FlutterBluePlus.startScan(timeout: timeout);
      } catch (e) {
        if (!controller.isClosed) {
          controller.addError(e);
          await controller.close();
        }
      }
    }

    unawaited(start());
    Future.delayed(timeout, () async {
      await stopScan();
      if (!controller.isClosed) await controller.close();
    });

    controller.onCancel = () async {
      await sub?.cancel();
      await FlutterBluePlus.stopScan();
    };

    return controller.stream;
  }

  @override
  Future<ScannedDevice?> findCubeXDevice({
    required Duration timeout,
    String? preferredId,
  }) async {
    ScannedDevice? best;
    ScannedDevice? preferred;
    final sub = scanDevices(timeout: timeout).listen((list) {
      for (final d in list) {
        if (preferredId != null && d.id == preferredId) {
          preferred = d;
        }
        if (best == null || d.rssi > best!.rssi) {
          best = d;
        }
      }
    });

    await Future.delayed(timeout);
    await sub.cancel();
    await stopScan();
    return preferred ?? best;
  }

  @override
  Future<void> stopScan() => FlutterBluePlus.stopScan();

  @override
  Future<void> connect(ScannedDevice scanned) async {
    await _ble.connect(scanned.device);
    _deviceName = scanned.name;
  }

  @override
  Future<void> connectByRemoteId(String remoteId) async {
    await _ble.connectByRemoteId(remoteId);
    _deviceName = BleUuids.deviceNamePrefix;
  }

  @override
  Future<void> disconnect() async {
    await _ble.disconnect();
    _deviceName = null;
    _connectedWifiSsid = null;
  }

  @override
  Stream<BluetoothConnectionState> watchBleLinkState() =>
      _ble.watchConnectionState();

  @override
  Stream<DeviceStatus> watchDeviceStatusPush() {
    return _ble.parsedResponses
        .map(BleCommand.parseDeviceStatus)
        .where((s) => s != null)
        .cast<DeviceStatus>();
  }

  @override
  Future<DeviceStatus?> performHandshake() async {
    final pushed = await _waitForModeStatus(BleTimeouts.handshakeWait);
    if (pushed != null) {
      _syncWifiFromStatus(pushed);
      return pushed;
    }
    return getDeviceStatus();
  }

  Future<DeviceStatus?> _waitForModeStatus(Duration timeout) async {
    final completer = Completer<DeviceStatus?>();
    late final StreamSubscription<BleResponse> sub;
    sub = _ble.parsedResponses.listen((response) {
      final status = BleCommand.parseDeviceStatus(response);
      if (status != null && !completer.isCompleted) {
        completer.complete(status);
      }
    });

    try {
      return await completer.future.timeout(timeout);
    } on TimeoutException {
      return null;
    } finally {
      await sub.cancel();
    }
  }

  void _syncWifiFromStatus(DeviceStatus status) {
    if (status.wifiSsid != null) {
      _connectedWifiSsid = status.wifiSsid;
    }
  }

  @override
  Future<List<WifiAp>> scanWifi() async {
    final res = await _ble.sendCommandSequence(
      BleCommand.scanWifi(),
      acceptFirst: acceptScanWifiFirst,
      acceptNext: acceptDataOrFail,
    );
    return BleCommand.parseScanResult(res);
  }

  @override
  Future<BleResponse> provisionWifi(String ssid, String password) async {
    final err = BleCommand.validateWifiCredentials(ssid, password);
    if (err != null) {
      return BleFail(err);
    }
    final res = await _ble.sendCommand(
      BleCommand.setWifi(ssid, password),
      accept: acceptOkOrFail,
    );
    if (res is BleOk) {
      _connectedWifiSsid = ssid;
    }
    return res;
  }

  @override
  Future<WifiStatus> getWifiStatus() async {
    if (!_ble.isConnected) {
      return const WifiStatus(phase: WifiPhase.disconnected);
    }
    final res = await _ble.sendCommand(
      BleCommand.getWifi(),
      accept: acceptDataOrFail,
    );
    final wifi = BleCommand.parseWifiStatus(res) ??
        const WifiStatus(phase: WifiPhase.disconnected);
    return _enrichWifi(wifi);
  }

  @override
  Future<DeviceStatus?> getDeviceStatus() async {
    if (!_ble.isConnected) {
      return null;
    }
    final res = await _ble.sendCommand(
      BleCommand.status(),
      accept: acceptDataOrFail,
    );

    if (res is BleFail) {
      return _ble.isConnected
          ? DeviceStatus.fromWifi(
              bleConnected: true,
              wifi: const WifiStatus(phase: WifiPhase.disconnected),
            )
          : null;
    }

    final status = BleCommand.parseDeviceStatus(res);
    if (status == null) {
      return _ble.isConnected
          ? DeviceStatus.fromWifi(
              bleConnected: true,
              wifi: const WifiStatus(phase: WifiPhase.disconnected),
            )
          : null;
    }

    _syncWifiFromStatus(status);
    return status;
  }

  @override
  Stream<WifiStatus> watchWifiStatus() {
    return _ble.parsedResponses
        .where((r) => r is BleData)
        .map((r) => BleCommand.parseWifiStatus(r))
        .where((s) => s != null)
        .map((s) => _enrichWifi(s!));
  }

  @override
  Future<BleResponse> clearWifi() => _ble.sendCommand(
        BleCommand.clearWifi(),
        accept: acceptOkOrFail,
      );

  @override
  Future<BleResponse> factoryReset() => _ble.sendCommand(
        BleCommand.factoryReset(),
        accept: acceptOkOrFail,
      );

  @override
  Future<BleResponse> switchPage(int pageId) async {
    return _ble.sendCommand(
      BleCommand.page(pageId),
      accept: acceptOkOrFail,
    );
  }

  @override
  Future<BleResponse> sendMotorCommand(String direction, int speed) async {
    return _ble.sendCommand(
      BleCommand.motor(direction, speed),
      accept: acceptOkOrFail,
    );
  }

  @override
  Future<BleResponse> stopMotor() => _ble.sendCommand(
        MotorDirections.stop,
        accept: acceptOkOrFail,
      );

  @override
  Future<BleResponse> setExpression(String mood) async {
    return _ble.sendCommand(
      BleCommand.setExpression(mood),
      accept: acceptOkOrFail,
    );
  }

  @override
  Future<BleResponse> triggerAnimation(String anim) async {
    return _ble.sendCommand(
      BleCommand.triggerAnimation(anim),
      accept: acceptOkOrFail,
    );
  }

  @override
  Future<BleResponse> setEyePosition(String position) async {
    return _ble.sendCommand(
      BleCommand.setEyePosition(position),
      accept: acceptOkOrFail,
    );
  }

  @override
  Future<CarouselConfig?> getCarouselConfig() async {
    if (!_ble.isConnected) return null;
    final res = await _ble.sendCommand(
      BleCommand.getCarousel(),
      accept: acceptDataOrFail,
    );
    return BleCommand.parseCarouselConfig(res);
  }

  @override
  Future<BleResponse> setCarouselMode(String command) async {
    if (!_ble.isConnected) {
      return const BleFail('未连接设备');
    }
    return _ble.sendCommand(
      command,
      accept: acceptOkOrFail,
    );
  }

  @override
  Future<BleResponse> applyCarouselConfig(CarouselConfig config) async {
    if (!_ble.isConnected) {
      return const BleFail('未连接设备');
    }
    BleResponse last = const BleOk();
    for (final command in config.applyCommands) {
      last = await setCarouselMode(command);
      if (last is BleFail) return last;
    }
    return last;
  }

  @override
  Future<BleResponse> sendInfo(String title, String content) async {
    return _ble.sendCommand(
      BleCommand.sendInfo(title, content),
      accept: acceptOkOrFail,
    );
  }

  @override
  Future<BleResponse> setExploreOn() => _ble.sendCommand(
        BleCommand.exploreOn(),
        accept: acceptOkOrFail,
      );

  @override
  Future<BleResponse> setExploreOff() => _ble.sendCommand(
        BleCommand.exploreOff(),
        accept: acceptOkOrFail,
      );

  @override
  Future<bool?> getExploreStatus() async {
    if (!_ble.isConnected) return null;
    final res = await _ble.sendCommand(
      BleCommand.exploreStatus(),
      accept: (r) => r is BleData || r is BleFail,
    );
    if (res is BleFail) return null;
    return BleCommand.parseExploreStatus(res);
  }

  @override
  Future<ExploreConfig?> getExploreConfig() async {
    if (!_ble.isConnected) return null;
    final res = await _ble.sendCommand(
      BleCommand.getExploreConfig(),
      accept: acceptDataOrFail,
    );
    return BleCommand.parseExploreConfig(res);
  }

  @override
  Future<BleResponse> applyExploreConfig(ExploreConfig config) async {
    if (!_ble.isConnected) {
      return const BleFail('未连接设备');
    }
    BleResponse last = const BleOk();
    for (final command in config.applyCommands) {
      last = await _ble.sendCommand(command, accept: acceptOkOrFail);
      if (last is BleFail) return last;
    }
    return last;
  }

  @override
  Future<int?> getBrightness() async {
    if (!_ble.isConnected) return null;
    final res = await _ble.sendCommand(
      BleCommand.getBrightness(),
      accept: (r) => r is BleData || r is BleFail,
    );
    return BleCommand.parseBrightness(res);
  }

  @override
  Future<BleResponse> setBrightness(int percent) async {
    return _ble.sendCommand(
      BleCommand.setBrightness(percent),
      accept: acceptOkOrFail,
    );
  }

  @override
  Future<bool?> getClaudeCodeEnabled() async {
    if (!_ble.isConnected) return null;
    final res = await _ble.sendCommand(
      BleCommand.getClaudeCodeEnabled(),
      accept: acceptDataOrFail,
    );
    return BleCommand.parseClaudeCodeEnabled(res);
  }

  @override
  Future<BleResponse> setClaudeCodeEnabled(bool enabled) {
    return _ble.sendCommand(
      BleCommand.setClaudeCodeEnabled(enabled),
      accept: acceptOkOrFail,
    );
  }
}
