import 'package:flutter/material.dart';

import '../../domain/models/device_status.dart';
import '../../domain/models/wifi_status.dart';

/// User-facing interpretation of live device data for the home dashboard.
class DeviceSnapshot {
  const DeviceSnapshot({
    required this.deviceName,
    required this.phoneLinked,
    this.status,
    this.refreshedAt,
  });

  factory DeviceSnapshot.from({
    required String? connectedDeviceName,
    required bool phoneLinked,
    DeviceStatus? status,
    DateTime? refreshedAt,
  }) {
    return DeviceSnapshot(
      deviceName: connectedDeviceName ?? 'Cube-X',
      phoneLinked: phoneLinked,
      status: status,
      refreshedAt: refreshedAt,
    );
  }

  final String deviceName;
  final bool phoneLinked;
  final DeviceStatus? status;
  final DateTime? refreshedAt;

  bool get isLoading => status == null;

  /// BLE session is up — for dashboard "在线" tiles (not full WiFi readiness).
  bool get isBleOnline {
    if (!phoneLinked || isLoading) return false;
    // Trust the live BLE link when STATUS payload is placeholder or stale.
    return _s.bleConnected || phoneLinked;
  }

  DeviceStatus get _s => status ?? DeviceStatus.placeholder;

  DeviceHealth get health {
    if (isLoading) return DeviceHealth.loading;
    if (!phoneLinked) return DeviceHealth.offline;

    final s = _s;
    if (s.isSetupMode || s.configSubState == 0 || s.stateId == 9) {
      return DeviceHealth.provisioning;
    }
    if (s.configSubState == 2 || s.wifiPhase == WifiPhase.failed) {
      return DeviceHealth.needsAttention;
    }
    if (s.wifiPhase == WifiPhase.connecting || s.stateId == 10) {
      return DeviceHealth.connecting;
    }
    if (s.wifiPhase == WifiPhase.reconnecting) {
      return DeviceHealth.ready;
    }
    if (s.isPlaceholder) return DeviceHealth.syncPending;
    if (!s.bleConnected) return DeviceHealth.offline;
    if (s.wifiPhase == WifiPhase.disconnected) {
      return DeviceHealth.needsAttention;
    }
    return DeviceHealth.ready;
  }

  String get headline => switch (health) {
        DeviceHealth.loading => '正在读取设备…',
        DeviceHealth.offline => '未连接 Cube-X',
        DeviceHealth.provisioning => '设备正在配网',
        DeviceHealth.connecting => '正在接入 WiFi',
        DeviceHealth.syncPending => '已连接，同步屏幕状态',
        DeviceHealth.needsAttention => '需要你留意一下',
        DeviceHealth.ready => '一切正常',
      };

  String get subheadline => switch (health) {
        DeviceHealth.loading => '通过蓝牙获取 $deviceName 的实时信息',
        DeviceHealth.offline => '前往「设置」或连接流程，用手机蓝牙配对设备',
        DeviceHealth.provisioning =>
          _s.configSubLabel ?? '请在设备上完成 WiFi 配置',
        DeviceHealth.connecting => '设备正在尝试加入局域网，请稍候',
        DeviceHealth.syncPending =>
          'WiFi 与蓝牙已就绪，固件尚未上报当前显示页面',
        DeviceHealth.needsAttention => _attentionMessage,
        DeviceHealth.ready => _readyMessage,
      };

  String get _attentionMessage {
    final s = _s;
    if (s.configSubState == 2) return '配网未成功，可在设置中重新配置 WiFi';
    if (s.wifiPhase == WifiPhase.failed) return 'WiFi 连接失败，请检查路由器或密码';
    if (s.wifiPhase == WifiPhase.disconnected) {
      return '设备尚未连上 WiFi，部分功能需要局域网';
    }
    return '连接状态异常，可下拉刷新重试';
  }

  String get _readyMessage {
    final s = _s;
    if (s.wifiConnected && s.wifiSsid != null) {
      final ip = s.ipAddress;
      return ip != null
          ? '已连上 ${s.wifiSsid} · $ip'
          : '已连上 ${s.wifiSsid}';
    }
    if (s.wifiConnected) return '手机已连接 · 设备 WiFi 已接通';
    return '手机蓝牙已连接，可遥控与调试表情';
  }

  String? get lastSyncedLabel {
    if (refreshedAt == null) return null;
    final t = refreshedAt!;
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    final s = t.second.toString().padLeft(2, '0');
    return '更新于 $h:$m:$s';
  }

  String get screenTitle => _s.isPlaceholder ? '屏幕内容未知' : _s.pageLabel;

  String get screenSubtitle {
    if (_s.isPlaceholder) {
      return '固件升级后将显示时钟、天气、行情等模式';
    }
    return _s.pageDescription ?? _s.stateLabel;
  }

  IconData get screenIcon => _s.pageIcon;

  Color get screenAccent => _s.pageAccent;

  bool get showScreenBadge => !_s.isPlaceholder && _s.pageId >= 0;

  ConnectionInfo get phoneConnection => ConnectionInfo(
        title: '手机蓝牙',
        value: phoneLinked && _s.bleConnected ? '已连接' : '未连接',
        detail: phoneLinked ? '可发送遥控与表情指令' : '连接后可控制 $deviceName',
        ok: phoneLinked && _s.bleConnected,
        icon: Icons.bluetooth_rounded,
        tint: AppSnapshotColors.ble,
      );

  ConnectionInfo get wifiConnection {
    final s = _s;
    return ConnectionInfo(
      title: '设备 WiFi',
      value: s.wifiLabel,
      detail: s.wifiSubtitle ?? _wifiDetailHint(s),
      ok: s.wifiPhase == WifiPhase.connected,
      icon: Icons.wifi_rounded,
      tint: AppSnapshotColors.wifi,
    );
  }

  String? _wifiDetailHint(DeviceStatus s) => switch (s.wifiPhase) {
        WifiPhase.connecting => '正在尝试加入路由器',
        WifiPhase.reconnecting => '设备正在后台重连 WiFi',
        WifiPhase.failed => '请检查 SSID 与密码',
        WifiPhase.disconnected => '配网后设备才能拉取天气等数据',
        WifiPhase.connected => null,
      };

  List<QuickActionItem> get quickActions {
    if (!phoneLinked) return const [];
    return const [
      QuickActionItem(
        label: '遥控',
        description: '方向与速度',
        icon: Icons.sports_esports_rounded,
        route: '/remote',
      ),
      QuickActionItem(
        label: '表情',
        description: '心情与眼神',
        icon: Icons.sentiment_satisfied_alt_rounded,
        route: '/expression',
      ),
    ];
  }

  bool get showSyncBanner => !isLoading && phoneLinked && _s.isPlaceholder;

  String get syncBannerText =>
      '设备状态接口尚未就绪。当前展示 WiFi / 蓝牙连接情况，屏幕模式将在固件支持后自动出现。';
}

enum DeviceHealth {
  loading,
  offline,
  provisioning,
  connecting,
  syncPending,
  needsAttention,
  ready,
}

class ConnectionInfo {
  const ConnectionInfo({
    required this.title,
    required this.value,
    required this.ok,
    required this.icon,
    required this.tint,
    this.detail,
  });

  final String title;
  final String value;
  final String? detail;
  final bool ok;
  final IconData icon;
  final Color tint;
}

class QuickActionItem {
  const QuickActionItem({
    required this.label,
    required this.description,
    required this.icon,
    required this.route,
  });

  final String label;
  final String description;
  final IconData icon;
  final String route;
}

abstract final class AppSnapshotColors {
  static const ble = Color(0xFF1A1A2E);
  static const wifi = Color(0xFF3B82F6);
  static const screen = Color(0xFFE94560);
}

extension DeviceStatusHomePresentation on DeviceStatus {
  String get wifiShortLabel => wifiLabel;

  String? get wifiDetailSubtitle => wifiSubtitle;

  String? get pageDescription => switch (pageId) {
        0 => '立方体屏幕显示当前时间',
        1 => '滚动展示加密货币价格',
        2 => '显示当地天气信息',
        3 => '展示股票或行情数据',
        4 => '表情模式，可配合 App 调试眼神',
        _ => null,
      };

  IconData get pageIcon => switch (pageId) {
        0 => Icons.schedule_rounded,
        1 => Icons.currency_bitcoin_rounded,
        2 => Icons.cloud_rounded,
        3 => Icons.candlestick_chart_rounded,
        4 => Icons.emoji_emotions_rounded,
        _ => Icons.dashboard_rounded,
      };

  Color get pageAccent => switch (pageId) {
        0 => const Color(0xFF6366F1),
        1 => const Color(0xFFF59E0B),
        2 => const Color(0xFF3B82F6),
        3 => const Color(0xFF10B981),
        4 => const Color(0xFFE94560),
        _ => const Color(0xFF5C6370),
      };
}
