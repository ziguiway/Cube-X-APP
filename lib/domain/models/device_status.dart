import 'device_mode.dart';
import 'wifi_status.dart';

/// 固件 `STATUS` / 连接后主动推送的 `DATA:mode=...` 解析结果。
class DeviceStatus {
  const DeviceStatus({
    required this.deviceMode,
    required this.bleConnected,
    required this.wifiPhase,
    this.ipAddress,
    this.wifiSsid,
    required this.pageId,
    this.carousel,
    this.isPlaceholder = false,
    this.stateId = 0,
    this.configSubState,
  });

  static const placeholder = DeviceStatus(
    deviceMode: DeviceMode.ready,
    bleConnected: true,
    wifiPhase: WifiPhase.disconnected,
    pageId: -1,
    isPlaceholder: true,
  );

  final DeviceMode deviceMode;
  final bool isPlaceholder;
  final bool bleConnected;
  final WifiPhase wifiPhase;
  final String? ipAddress;
  final String? wifiSsid;
  final int pageId;
  final String? carousel;

  /// 兼容旧 UI：原 stateId 字段，新协议不再使用。
  final int stateId;
  final int? configSubState;

  bool get isSetupMode => deviceMode == DeviceMode.setup;
  bool get isReadyMode => deviceMode == DeviceMode.ready;
  bool get wifiConnected => wifiPhase == WifiPhase.connected;

  DeviceStatus withWifi(WifiStatus wifi) {
    return DeviceStatus(
      deviceMode: deviceMode,
      bleConnected: bleConnected,
      wifiPhase: wifi.phase,
      ipAddress: wifi.ipAddress ?? ipAddress,
      wifiSsid: wifi.ssid ?? wifiSsid,
      pageId: pageId,
      carousel: carousel,
      isPlaceholder: isPlaceholder,
      stateId: stateId,
      configSubState: configSubState,
    );
  }

  static DeviceStatus fromWifi({
    required bool bleConnected,
    required WifiStatus wifi,
    DeviceMode deviceMode = DeviceMode.ready,
    int pageId = -1,
    bool isPlaceholder = false,
  }) {
    return DeviceStatus(
      deviceMode: deviceMode,
      bleConnected: bleConnected,
      wifiPhase: wifi.phase,
      ipAddress: wifi.ipAddress,
      wifiSsid: wifi.ssid,
      pageId: pageId,
      isPlaceholder: isPlaceholder,
    );
  }

  /// 解析 `DATA:` 正文。支持新 `mode=ready,wifi=...` 与旧 `1,connected,...` 格式。
  static DeviceStatus? fromDataPayload(String payload) {
    if (payload == 'status_placeholder') {
      return placeholder;
    }
    if (payload.startsWith('mode=')) {
      return _fromModePayload(payload);
    }
    return _fromLegacyPayload(payload);
  }

  static DeviceStatus? _fromModePayload(String payload) {
    final fields = _parseKeyValuePayload(payload);
    final mode = _parseDeviceMode(fields['mode']);
    if (mode == null) return null;

    final wifiToken = fields['wifi'] ?? 'none';
    final bleToken = fields['ble'];
    final page = int.tryParse(fields['page'] ?? '') ?? -1;

    return DeviceStatus(
      deviceMode: mode,
      bleConnected: bleToken == 'connected' || bleToken == null,
      wifiPhase: _wifiPhaseFromToken(wifiToken),
      ipAddress: fields['ip'],
      wifiSsid: fields['ssid'],
      pageId: page,
      carousel: fields['carousel'],
    );
  }

  static DeviceStatus? _fromLegacyPayload(String payload) {
    final parts = payload.split(',');
    if (parts.length < 5) return null;

    int n = parts.length;
    int? configSub;
    final lastNum = int.tryParse(parts[n - 1]);
    if (n >= 6 && lastNum != null && lastNum >= 0 && lastNum <= 2) {
      configSub = lastNum;
      n -= 1;
    }

    final stateId = int.tryParse(parts[n - 1]) ?? 0;
    final pageId = int.tryParse(parts[n - 2]) ?? -1;
    final ip = parts[n - 3].isEmpty ? null : parts[n - 3];
    final wifiStr = parts[1];
    final bt = parts[0] == '1';

    return DeviceStatus(
      deviceMode: DeviceMode.ready,
      bleConnected: bt,
      wifiPhase: _wifiPhaseFromToken(wifiStr),
      ipAddress: ip,
      pageId: pageId,
      stateId: stateId,
      configSubState: configSub,
    );
  }

  static Map<String, String> _parseKeyValuePayload(String payload) {
    final fields = <String, String>{};
    for (final part in payload.split(',')) {
      final eq = part.indexOf('=');
      if (eq <= 0) continue;
      fields[part.substring(0, eq)] = part.substring(eq + 1);
    }
    return fields;
  }

  static DeviceMode? _parseDeviceMode(String? raw) => switch (raw) {
        'setup' => DeviceMode.setup,
        'ready' => DeviceMode.ready,
        _ => null,
      };

  WifiStatus get wifiStatus =>
      WifiStatus(phase: wifiPhase, ipAddress: ipAddress, ssid: wifiSsid);

  String get bleLabel => bleConnected ? '已连接' : '未连接';

  String get wifiLabel => wifiStatus.displayTitle;

  String? get wifiSubtitle => wifiStatus.displaySubtitle;

  String? get heroNetworkLine {
    if (!wifiConnected && wifiPhase != WifiPhase.reconnecting) return null;
    final name = wifiSsid;
    final ip = ipAddress;
    if (name != null && ip != null) return '$name · $ip';
    return name ?? ip;
  }

  String get pageLabel => isPlaceholder
      ? '设备状态接口待固件实现'
      : (pageId < 0 ? '非内容页' : (_pageLabels[pageId] ?? '页 $pageId'));

  String get stateLabel =>
      isPlaceholder ? '—' : (_stateLabels[stateId] ?? '状态 $stateId');

  String? get configSubLabel => switch (configSubState) {
        0 => '等待 WiFi 凭据',
        1 => '配网成功',
        2 => '配网失败',
        _ => null,
      };

  static const _pageLabels = {
    0: '时钟',
    1: '加密货币',
    2: '天气',
    3: '行情',
    4: '表情',
    5: '智能家居',
  };

  static WifiPhase _wifiPhaseFromToken(String token) {
    if (token == 'connected' || token.startsWith('connected,')) {
      return WifiPhase.connected;
    }
    return switch (token) {
      'none' || 'disconnected' => WifiPhase.disconnected,
      'connecting' => WifiPhase.connecting,
      'reconnecting' => WifiPhase.reconnecting,
      'failed' || 'connect_failed' => WifiPhase.failed,
      _ => WifiPhase.disconnected,
    };
  }

  static const _stateLabels = {
    1: '启动',
    8: '等待蓝牙',
    9: '配网',
    10: 'WiFi 连接中',
    3: '时钟',
    4: '加密货币',
    5: '天气',
    6: '行情',
  };
}
