import '../../domain/models/device_status.dart';
import '../../domain/models/wifi_status.dart';

/// BLE 链路阶段（与固件 `wifi` 字段独立）。
enum BleLinkPhase {
  /// 未连接或已断开。
  disconnected,

  /// 正在 connect / 握手 / 自动回连。
  connecting,

  /// GATT 已连接且握手完成。
  connected,
}

/// 全局连接状态，供顶栏与各页面读取。
class AppConnectionState {
  const AppConnectionState({
    this.linkPhase = BleLinkPhase.disconnected,
    this.deviceStatus,
    this.isAutoReconnecting = false,
    this.isExploreMode = false,
    this.lastError,
  });

  final BleLinkPhase linkPhase;
  final DeviceStatus? deviceStatus;
  final bool isAutoReconnecting;
  final bool isExploreMode;
  final String? lastError;

  bool get isBleConnected => linkPhase == BleLinkPhase.connected;

  /// 顶部应显示「连接中…」黄条。
  bool get showReconnectBanner =>
      isAutoReconnecting || linkPhase == BleLinkPhase.connecting;

  /// WiFi 临时丢失（`wifi=reconnecting`），控制命令仍可用。
  bool get showWifiReconnectingBanner =>
      deviceStatus?.wifiPhase == WifiPhase.reconnecting;

  AppConnectionState copyWith({
    BleLinkPhase? linkPhase,
    DeviceStatus? deviceStatus,
    bool? isAutoReconnecting,
    bool? isExploreMode,
    String? lastError,
    bool clearError = false,
    bool clearStatus = false,
  }) {
    return AppConnectionState(
      linkPhase: linkPhase ?? this.linkPhase,
      deviceStatus: clearStatus ? null : (deviceStatus ?? this.deviceStatus),
      isAutoReconnecting: isAutoReconnecting ?? this.isAutoReconnecting,
      isExploreMode: isExploreMode ?? this.isExploreMode,
      lastError: clearError ? null : (lastError ?? this.lastError),
    );
  }
}
