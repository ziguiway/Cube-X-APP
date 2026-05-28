import 'wifi_status.dart';

/// 固件 STATUS：DATA:bt,wifi,ip,page,stateId[,configSub]
class DeviceStatus {
  const DeviceStatus({
    required this.bleConnected,
    required this.wifiPhase,
    this.ipAddress,
    this.wifiSsid,
    required this.pageId,
    required this.stateId,
    this.configSubState,
    this.isPlaceholder = false,
  });

  static const placeholder = DeviceStatus(
    bleConnected: true,
    wifiPhase: WifiPhase.disconnected,
    pageId: -1,
    stateId: 0,
    isPlaceholder: true,
  );

  final bool isPlaceholder;
  final bool bleConnected;
  final WifiPhase wifiPhase;
  final String? ipAddress;
  final String? wifiSsid;
  final int pageId;
  final int stateId;
  final int? configSubState;

  bool get wifiConnected => wifiPhase == WifiPhase.connected;

  /// Prefer [wifi] from `GET_WIFI` — firmware `STATUS` may still be a placeholder.
  DeviceStatus withWifi(WifiStatus wifi) {
    return DeviceStatus(
      bleConnected: bleConnected,
      wifiPhase: wifi.phase,
      ipAddress: wifi.ipAddress ?? ipAddress,
      wifiSsid: wifi.ssid ?? wifiSsid,
      pageId: pageId,
      stateId: stateId,
      configSubState: configSubState,
      isPlaceholder: isPlaceholder,
    );
  }

  static DeviceStatus fromWifi({
    required bool bleConnected,
    required WifiStatus wifi,
    int pageId = -1,
    int stateId = 0,
    bool isPlaceholder = false,
  }) {
    return DeviceStatus(
      bleConnected: bleConnected,
      wifiPhase: wifi.phase,
      ipAddress: wifi.ipAddress,
      wifiSsid: wifi.ssid,
      pageId: pageId,
      stateId: stateId,
      isPlaceholder: isPlaceholder,
    );
  }

  static DeviceStatus? fromDataPayload(String payload) {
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

    final phase = _wifiPhaseFromToken(wifiStr);

    return DeviceStatus(
      bleConnected: bt,
      wifiPhase: phase,
      ipAddress: ip,
      pageId: pageId,
      stateId: stateId,
      configSubState: configSub,
    );
  }

  WifiStatus get wifiStatus => WifiStatus(phase: wifiPhase, ipAddress: ipAddress, ssid: wifiSsid);

  String get bleLabel => bleConnected ? '已连接' : '未连接';

  String get wifiLabel => wifiStatus.displayTitle;

  String? get wifiSubtitle => wifiStatus.displaySubtitle;

  String? get heroNetworkLine {
    if (!wifiConnected) return null;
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
  };
  static WifiPhase _wifiPhaseFromToken(String token) {
    if (token == 'connected' || token.startsWith('connected,')) {
      return WifiPhase.connected;
    }
    return switch (token) {
      'connecting' => WifiPhase.connecting,
      'failed' || 'connect_failed' => WifiPhase.failed,
      'disconnected' => WifiPhase.disconnected,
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
