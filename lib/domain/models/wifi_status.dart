enum WifiPhase { disconnected, connecting, connected, failed }

class WifiStatus {
  const WifiStatus({
    required this.phase,
    this.ipAddress,
  });

  final WifiPhase phase;
  final String? ipAddress;

  bool get connected => phase == WifiPhase.connected;

  static WifiStatus fromDataPayload(String payload) {
    if (payload == 'disconnected') {
      return const WifiStatus(phase: WifiPhase.disconnected);
    }
    if (payload == 'connecting') {
      return const WifiStatus(phase: WifiPhase.connecting);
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

  String get label => switch (phase) {
        WifiPhase.disconnected => '未连接',
        WifiPhase.connecting => '连接中',
        WifiPhase.connected => ipAddress != null ? '已连接 $ipAddress' : '已连接',
        WifiPhase.failed => '连接失败',
      };
}
