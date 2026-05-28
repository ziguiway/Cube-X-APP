import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../core/ble/ble_client.dart';
import '../core/ble/ble_command.dart';
import '../core/ble/ble_constants.dart';
import '../domain/models/ble_response.dart';
import '../domain/models/carousel_config.dart';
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
  String? get connectedDeviceName => _deviceName;

  @override
  String? get connectedWifiSsid => _connectedWifiSsid;

  WifiStatus _enrichWifi(WifiStatus wifi) => WifiStatus(
        phase: wifi.phase,
        ipAddress: wifi.ipAddress,
        ssid: _connectedWifiSsid,
      );

  @override
  Stream<List<ScannedDevice>> scanDevices({Duration timeout = const Duration(seconds: 8)}) {
    final controller = StreamController<List<ScannedDevice>>();
    final map = <String, ScannedDevice>{};
    StreamSubscription<List<ScanResult>>? sub;

    Future<void> start() async {
      await FlutterBluePlus.stopScan();
      sub = FlutterBluePlus.scanResults.listen((results) {
        for (final r in results) {
          if (!BleClient.matchesCubeX(r)) continue;
          final name = r.device.platformName.isNotEmpty
              ? r.device.platformName
              : 'Cube-X';
          final id = r.device.remoteId.str;
          map[id] = ScannedDevice(
            device: r.device,
            name: name,
            rssi: r.rssi,
          );
        }
        controller.add(map.values.toList()
          ..sort((a, b) => b.rssi.compareTo(a.rssi)));
      });
      await FlutterBluePlus.startScan(timeout: timeout);
    }

    start();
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
  Future<void> stopScan() => FlutterBluePlus.stopScan();

  @override
  Future<void> connect(ScannedDevice scanned) async {
    await _ble.connect(scanned.device);
    _deviceName = scanned.name;
  }

  @override
  Future<void> disconnect() async {
    await _ble.disconnect();
    _deviceName = null;
    _connectedWifiSsid = null;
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
    // STATUS may still return status_placeholder; GET_WIFI is authoritative for WiFi.
    final wifiRaw = await _ble.sendCommand(
      BleCommand.getWifi(),
      accept: acceptDataOrFail,
    );
    final wifiParsed = wifiRaw is BleData
        ? BleCommand.parseWifiStatus(wifiRaw)
        : null;
    final wifi = _enrichWifi(
      wifiParsed ?? const WifiStatus(phase: WifiPhase.disconnected),
    );
    final bleUp = _ble.isConnected;

    final res = await _ble.sendCommand(
      BleCommand.status(),
      accept: acceptDataOrFail,
    );

    if (res is BleFail) {
      return bleUp ? DeviceStatus.fromWifi(bleConnected: true, wifi: wifi) : null;
    }

    if (res is BleData && res.payload == 'status_placeholder') {
      return DeviceStatus.fromWifi(
        bleConnected: bleUp,
        wifi: wifi,
        isPlaceholder: true,
      );
    }

    final status = BleCommand.parseDeviceStatus(res);
    if (status == null) {
      return bleUp ? DeviceStatus.fromWifi(bleConnected: true, wifi: wifi) : null;
    }

    return status.withWifi(wifi);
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
    final res = await _ble.sendCommand(
      BleCommand.getCarousel(),
      accept: acceptDataOrFail,
    );
    return BleCommand.parseCarouselConfig(res);
  }

  @override
  Future<BleResponse> setCarouselMode(String command) async {
    return _ble.sendCommand(
      command,
      accept: acceptOkOrFail,
    );
  }

  @override
  Future<BleResponse> sendInfo(String title, String content) async {
    return _ble.sendCommand(
      BleCommand.sendInfo(title, content),
      accept: acceptOkOrFail,
    );
  }
}
