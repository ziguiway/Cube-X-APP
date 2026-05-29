enum WifiPhase {
  disconnected,
  connecting,
  connected,
  reconnecting,
  failed,
}

class WifiStatus {
  const WifiStatus({
    required this.phase,
    this.ipAddress,
    this.ssid,
  });

  final WifiPhase phase;
  final String? ipAddress;
  final String? ssid;

  bool get connected => phase == WifiPhase.connected;

  static WifiStatus fromDataPayload(String payload) {
    if (payload == 'disconnected' || payload == 'none') {
      return const WifiStatus(phase: WifiPhase.disconnected);
    }
    if (payload == 'connecting') {
      return const WifiStatus(phase: WifiPhase.connecting);
    }
    if (payload == 'reconnecting') {
      return const WifiStatus(phase: WifiPhase.reconnecting);
    }
    if (payload == 'failed' || payload == 'connect_failed') {
      return const WifiStatus(phase: WifiPhase.failed);
    }
    if (payload.startsWith('connected,')) {
      final ip = payload.substring('connected,'.length);
      return WifiStatus(
        phase: WifiPhase.connected,
        ipAddress: ip.isEmpty ? null : ip,
      );
    }
    return const WifiStatus(phase: WifiPhase.disconnected);
  }

  /// Phase-only label (no SSID/IP — use [displayTitle] for UI).
  String get label => switch (phase) {
        WifiPhase.disconnected => '未连接',
        WifiPhase.connecting => '连接中',
        WifiPhase.connected => '已连接',
        WifiPhase.reconnecting => 'WiFi 重连中',
        WifiPhase.failed => '连接失败',
      };

  String get displayTitle => switch (phase) {
        WifiPhase.disconnected => '未连接',
        WifiPhase.connecting => '连接中',
        WifiPhase.connected => ssid ?? '已连接',
        WifiPhase.reconnecting => 'WiFi 重连中',
        WifiPhase.failed => '连接失败',
      };

  String? get displaySubtitle =>
      phase == WifiPhase.connected && ipAddress != null ? ipAddress : null;
}
