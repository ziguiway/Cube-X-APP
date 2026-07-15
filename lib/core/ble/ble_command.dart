import '../../domain/models/ble_response.dart';
import '../../domain/models/carousel_config.dart';
import '../../domain/models/device_status.dart';
import '../../domain/models/explore_config.dart';
import '../../domain/models/wifi_ap.dart';
import '../../domain/models/wifi_status.dart';

class BleCommand {
  static String scanWifi() => 'SCAN_WIFI';
  static String getWifi() => 'GET_WIFI';
  static String status() => 'STATUS';
  static String clearWifi() => 'CLEAR_WIFI';
  static String factoryReset() => 'FACTORY_RESET';
  static String setWifi(String ssid, String password) =>
      'SET_WIFI:$ssid,$password';
  static String page(int pageId) => 'PAGE:$pageId';

  static String? validateWifiCredentials(String ssid, String password) {
    if (ssid.isEmpty) return 'SSID 不能为空';
    if (ssid.contains(',') || password.contains(',')) {
      return 'SSID 和密码不能包含逗号';
    }
    return null;
  }

  static BleResponse parseResponse(String raw) => parseBleResponse(raw);

  static List<WifiAp> parseScanResult(BleResponse response) {
    if (response is! BleData) return [];
    return parseWifiScanData(response.payload);
  }

  static WifiStatus? parseWifiStatus(BleResponse response) {
    if (response is! BleData) return null;
    return WifiStatus.fromDataPayload(response.payload);
  }

  static DeviceStatus? parseDeviceStatus(BleResponse response) {
    if (response is! BleData) return null;
    return DeviceStatus.fromDataPayload(response.payload);
  }

  /// PAGE 成功时为 OK:pageId
  static int? parsePageOk(BleResponse response) {
    if (response is! BleOk) return null;
    return null;
  }

  static String commandResultMessage(BleResponse response) {
    return switch (response) {
      BleOk() => '执行成功',
      BleFail(:final reason) => '失败: $reason',
      BleData(:final payload) => '数据: $payload',
    };
  }

  static String motor(String direction, int speed) => '$direction:$speed';
  static String setExpression(String mood) => 'SET_EXPR:$mood';
  static String triggerAnimation(String anim) => 'EXPR_ANIM:$anim';
  static String setEyePosition(String pos) => 'EXPR_POS:$pos';
  static String getCarousel() => 'GET_CAROUSEL';
  static String sendInfo(String title, String content) =>
      'INFO:$title,$content';

  static String exploreOn() => 'EXPLORE:ON';
  static String exploreOff() => 'EXPLORE:OFF';
  static String exploreStatus() => 'EXPLORE:STATUS';

  static bool? parseExploreStatus(BleResponse response) {
    if (response is! BleData) return null;
    final payload = response.payload;
    if (!payload.startsWith('explore=')) return null;
    return payload.substring('explore='.length) == 'on';
  }

  static CarouselConfig? parseCarouselConfig(BleResponse response) {
    if (response is! BleData) return null;
    return CarouselConfig.fromDataPayload(response.payload);
  }

  // --- Explore config commands ---

  static String setExploreSpeed(int min, [int? max]) =>
      max != null ? 'SET_EXPLORE_SPEED:$min,$max' : 'SET_EXPLORE_SPEED:$min';
  static String setExploreLook(int minMs, int maxMs) =>
      'SET_EXPLORE_LOOK:$minMs,$maxMs';
  static String setExploreMove(int minMs, int maxMs) =>
      'SET_EXPLORE_MOVE:$minMs,$maxMs';
  static String setExploreMood(String mood) => 'SET_EXPLORE_MOOD:$mood';
  static String setExploreConfused(int chance) =>
      'SET_EXPLORE_CONFUSED:$chance';
  static String getExploreConfig() => 'GET_EXPLORE_CONFIG';

  static ExploreConfig? parseExploreConfig(BleResponse response) {
    if (response is! BleData) return null;
    return ExploreConfig.fromDataPayload(response.payload);
  }

  // --- Brightness commands ---

  static String setBrightness(int percent) => 'SET_BRIGHTNESS:$percent';
  static String getBrightness() => 'GET_BRIGHTNESS';

  static int? parseBrightness(BleResponse response) {
    if (response is! BleData) return null;
    return int.tryParse(response.payload);
  }

  // --- Claude Code commands ---

  static String getClaudeCodeEnabled() => 'GET_CLAUDE_CODE';
  static String setClaudeCodeEnabled(bool enabled) =>
      'SET_CLAUDE_CODE:${enabled ? 'ON' : 'OFF'}';

  static bool? parseClaudeCodeEnabled(BleResponse response) {
    if (response is! BleData) return null;
    return switch (response.payload.toLowerCase()) {
      'on' => true,
      'off' => false,
      _ => null,
    };
  }
}
