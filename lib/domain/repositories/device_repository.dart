import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../models/ble_response.dart';
import '../models/carousel_config.dart';
import '../models/device_status.dart';
import '../models/explore_config.dart';
import '../models/scanned_device.dart';
import '../models/wifi_ap.dart';
import '../models/wifi_status.dart';

abstract class DeviceRepository {
  Stream<List<ScannedDevice>> scanDevices({Duration timeout});
  Future<void> stopScan();
  Future<void> connect(ScannedDevice scanned);
  Future<void> connectByRemoteId(String remoteId);
  Future<ScannedDevice?> findCubeXDevice({
    required Duration timeout,
    String? preferredId,
  });
  Future<void> disconnect();
  bool get isConnected;
  String? get connectedRemoteId;
  String? get connectedDeviceName;
  String? get connectedWifiSsid;

  /// 连接后握手：等设备 ~150ms 推送 `DATA:mode=...`，超时则主动 `STATUS`。
  Future<DeviceStatus?> performHandshake();

  Stream<BluetoothConnectionState> watchBleLinkState();
  Stream<DeviceStatus> watchDeviceStatusPush();

  Future<List<WifiAp>> scanWifi();
  Future<BleResponse> provisionWifi(String ssid, String password);
  Future<WifiStatus> getWifiStatus();
  Stream<WifiStatus> watchWifiStatus();
  Future<DeviceStatus?> getDeviceStatus();
  Future<BleResponse> clearWifi();
  Future<BleResponse> factoryReset();
  Future<BleResponse> switchPage(int pageId);

  Future<BleResponse> sendMotorCommand(String direction, int speed);
  Future<BleResponse> stopMotor();
  Future<BleResponse> setExpression(String mood);
  Future<BleResponse> triggerAnimation(String anim);
  Future<BleResponse> setEyePosition(String position);
  Future<CarouselConfig?> getCarouselConfig();
  Future<BleResponse> setCarouselMode(String command);
  Future<BleResponse> applyCarouselConfig(CarouselConfig config);
  Future<BleResponse> sendInfo(String title, String content);

  Future<BleResponse> setExploreOn();
  Future<BleResponse> setExploreOff();
  Future<bool?> getExploreStatus();
  Future<ExploreConfig?> getExploreConfig();
  Future<BleResponse> applyExploreConfig(ExploreConfig config);

  Future<int?> getBrightness();
  Future<BleResponse> setBrightness(int percent);

  Future<bool?> getClaudeCodeEnabled();
  Future<BleResponse> setClaudeCodeEnabled(bool enabled);
}
