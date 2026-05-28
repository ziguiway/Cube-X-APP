import 'package:cube_x_app/domain/models/ble_response.dart';
import 'package:cube_x_app/domain/models/carousel_config.dart';
import 'package:cube_x_app/domain/models/device_status.dart';
import 'package:cube_x_app/domain/models/scanned_device.dart';
import 'package:cube_x_app/domain/models/wifi_ap.dart';
import 'package:cube_x_app/domain/models/wifi_status.dart';
import 'package:cube_x_app/domain/repositories/device_repository.dart';

class FakeDeviceRepository implements DeviceRepository {
  @override
  bool get isConnected => false;

  @override
  String? get connectedDeviceName => null;

  @override
  String? get connectedWifiSsid => null;

  @override
  Stream<List<ScannedDevice>> scanDevices({Duration timeout = const Duration(seconds: 8)}) {
    return Stream.value(const []);
  }

  @override
  Future<void> stopScan() async {}

  @override
  Future<void> connect(ScannedDevice scanned) async {}

  @override
  Future<void> disconnect() async {}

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
  Future<BleResponse> switchPage(int pageId) async => const BleOk();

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
  Future<BleResponse> sendInfo(String title, String content) async =>
      const BleOk();
}
