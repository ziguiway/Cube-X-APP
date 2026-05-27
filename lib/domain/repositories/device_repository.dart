import '../models/ble_response.dart';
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

  Future<List<WifiAp>> scanWifi();
  Future<BleResponse> provisionWifi(String ssid, String password);
  Future<WifiStatus> getWifiStatus();
  Future<DeviceStatus?> getDeviceStatus();
  Future<BleResponse> switchPage(int pageId);
}
