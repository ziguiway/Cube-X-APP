import 'package:cube_x_app/domain/models/ble_response.dart';
import 'package:cube_x_app/domain/models/carousel_config.dart';
import 'package:cube_x_app/domain/models/device_status.dart';
import 'package:cube_x_app/domain/models/explore_config.dart';
import 'package:cube_x_app/domain/models/scanned_device.dart';
import 'package:cube_x_app/domain/models/wifi_ap.dart';
import 'package:cube_x_app/domain/models/wifi_status.dart';
import 'package:cube_x_app/domain/repositories/device_repository.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class FakeDeviceRepository implements DeviceRepository {
  final switchedPages = <int>[];

  @override
  bool get isConnected => false;

  @override
  String? get connectedRemoteId => null;

  @override
  String? get connectedDeviceName => null;

  @override
  String? get connectedWifiSsid => null;

  @override
  Stream<List<ScannedDevice>> scanDevices(
      {Duration timeout = const Duration(seconds: 8)}) {
    return Stream.value(const []);
  }

  @override
  Future<ScannedDevice?> findCubeXDevice({
    required Duration timeout,
    String? preferredId,
  }) async =>
      null;

  @override
  Future<void> stopScan() async {}

  @override
  Future<void> connect(ScannedDevice scanned) async {}

  @override
  Future<void> connectByRemoteId(String remoteId) async {}

  @override
  Future<void> disconnect() async {}

  @override
  Future<DeviceStatus?> performHandshake() async => null;

  @override
  Stream<BluetoothConnectionState> watchBleLinkState() => const Stream.empty();

  @override
  Stream<DeviceStatus> watchDeviceStatusPush() => const Stream.empty();

  @override
  Future<List<WifiAp>> scanWifi() async => [];

  @override
  Future<BleResponse> provisionWifi(String ssid, String password) async =>
      const BleOk();

  @override
  Future<WifiStatus> getWifiStatus() async =>
      const WifiStatus(phase: WifiPhase.disconnected);

  @override
  Stream<WifiStatus> watchWifiStatus() => const Stream.empty();

  @override
  Future<DeviceStatus?> getDeviceStatus() async => null;

  @override
  Future<BleResponse> clearWifi() async => const BleOk();

  @override
  Future<BleResponse> factoryReset() async => const BleOk();

  @override
  Future<BleResponse> switchPage(int pageId) async {
    switchedPages.add(pageId);
    return const BleOk();
  }

  @override
  Future<BleResponse> sendMotorCommand(String direction, int speed) async =>
      const BleOk();

  @override
  Future<BleResponse> stopMotor() async => const BleOk();

  @override
  Future<BleResponse> setExpression(String mood) async => const BleOk();

  @override
  Future<BleResponse> triggerAnimation(String anim) async => const BleOk();

  @override
  Future<BleResponse> setEyePosition(String position) async => const BleOk();

  @override
  Future<CarouselConfig?> getCarouselConfig() async => null;

  @override
  Future<BleResponse> setCarouselMode(String command) async => const BleOk();

  @override
  Future<BleResponse> applyCarouselConfig(CarouselConfig config) async =>
      const BleOk();

  @override
  Future<BleResponse> sendInfo(String title, String content) async =>
      const BleOk();

  @override
  Future<BleResponse> setExploreOn() async => const BleOk();

  @override
  Future<BleResponse> setExploreOff() async => const BleOk();

  @override
  Future<bool?> getExploreStatus() async => false;

  @override
  Future<ExploreConfig?> getExploreConfig() async => null;

  @override
  Future<BleResponse> applyExploreConfig(ExploreConfig config) async =>
      const BleOk();

  @override
  Future<int?> getBrightness() async => null;

  @override
  Future<BleResponse> setBrightness(int percent) async => const BleOk();

  @override
  Future<bool?> getClaudeCodeEnabled() async => false;

  @override
  Future<BleResponse> setClaudeCodeEnabled(bool enabled) async => const BleOk();
}
