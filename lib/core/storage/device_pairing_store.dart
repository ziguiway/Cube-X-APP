import 'package:shared_preferences/shared_preferences.dart';

/// 本地持久化的配对信息。
///
/// 配网成功后写入；杀 App 冷启动时用于 BLE 直连，**不会**保存 WiFi 密码。
class DevicePairingStore {
  DevicePairingStore(this._prefs);

  static const _keyDeviceId = 'deviceId';
  static const _keyDeviceName = 'deviceName';
  static const _keyIsPaired = 'isPaired';
  static const _keyLastSsid = 'lastSsid';

  final SharedPreferences _prefs;

  /// 从 SharedPreferences 构造实例（在 Provider 中调用一次）。
  static Future<DevicePairingStore> create() async {
    final prefs = await SharedPreferences.getInstance();
    return DevicePairingStore(prefs);
  }

  String? get deviceId => _prefs.getString(_keyDeviceId);
  String get deviceName => _prefs.getString(_keyDeviceName) ?? 'Cube-X';
  bool get isPaired => _prefs.getBool(_keyIsPaired) ?? false;
  String? get lastSsid => _prefs.getString(_keyLastSsid);

  /// 首次收到 `mode=ready` 或配网完成后调用。
  Future<void> markPaired({
    required String deviceId,
    String deviceName = 'Cube-X',
    String? lastSsid,
  }) async {
    await _prefs.setString(_keyDeviceId, deviceId);
    await _prefs.setString(_keyDeviceName, deviceName);
    await _prefs.setBool(_keyIsPaired, true);
    if (lastSsid != null) {
      await _prefs.setString(_keyLastSsid, lastSsid);
    }
  }

  /// 仅更新展示用 SSID（例如 STATUS 推送里带了 ssid 字段）。
  Future<void> updateLastSsid(String ssid) async {
    await _prefs.setString(_keyLastSsid, ssid);
  }

  /// 设置页「忘记设备」：清本地缓存，可选配合固件 `CLEAR_WIFI`。
  Future<void> clear() async {
    await _prefs.remove(_keyDeviceId);
    await _prefs.remove(_keyDeviceName);
    await _prefs.remove(_keyIsPaired);
    await _prefs.remove(_keyLastSsid);
  }
}
