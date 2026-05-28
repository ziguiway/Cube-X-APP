import '../models/ble_response.dart';
import '../models/carousel_config.dart';
import '../models/device_status.dart';
import '../models/scanned_device.dart';
import '../models/wifi_ap.dart';
import '../models/wifi_status.dart';

abstract class DeviceRepository {
  Stream<List<ScannedDevice>> scanDevices({Duration timeout});
  Future<void> stopScan();
  Future<void> connect(ScannedDevice scanned);
  Future<void> disconnect();
  bool get isConnected;
  String? get connectedDeviceName;
  String? get connectedWifiSsid;

  Future<List<WifiAp>> scanWifi();
  Future<BleResponse> provisionWifi(String ssid, String password);
  Future<WifiStatus> getWifiStatus();
  Stream<WifiStatus> watchWifiStatus();
  Future<DeviceStatus?> getDeviceStatus();
  Future<BleResponse> switchPage(int pageId);

  Future<BleResponse> sendMotorCommand(String direction, int speed);
  Future<BleResponse> stopMotor();
  Future<BleResponse> setExpression(String mood);
  Future<BleResponse> triggerAnimation(String anim);
  Future<BleResponse> setEyePosition(String position);
  Future<CarouselConfig?> getCarouselConfig();
  Future<BleResponse> setCarouselMode(String command);
  Future<BleResponse> sendInfo(String title, String content);
}
