import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/ble_response.dart';
import '../../domain/models/device_status.dart';
import '../../domain/repositories/device_repository.dart';
import '../../core/providers/device_providers.dart';
import '../storage/device_pairing_store.dart';
import 'connection_state.dart';

/// 管理 BLE 自动回连、握手与全局连接状态。
///
/// 原则：已配对时断线只重连 BLE，**不清** `isPaired`，**不**跳全屏配网。
class ConnectionNotifier extends Notifier<AppConnectionState> {
  StreamSubscription<BluetoothConnectionState>? _linkSub;
  StreamSubscription<DeviceStatus>? _statusPushSub;
  bool _reconnectLoopRunning = false;

  @override
  AppConnectionState build() {
    ref.onDispose(_disposeSubscriptions);
    return const AppConnectionState();
  }

  DeviceRepository get _repo => ref.read(deviceRepositoryProvider);
  DevicePairingStore get _store => ref.read(devicePairingStoreProvider);

  /// 冷启动：已配对则按 §6.1 策略回连。
  Future<bool> reconnectPairedDevice() async {
    if (!_store.isPaired) return false;
    return _runReconnectLoop(fromColdStart: true);
  }

  /// 运行中 BLE 断开后的后台回连。
  Future<void> onBleDisconnected() async {
    if (!_store.isPaired || _reconnectLoopRunning) return;
    state = state.copyWith(
      linkPhase: BleLinkPhase.connecting,
      isAutoReconnecting: true,
      clearError: true,
    );
    await _runReconnectLoop(fromColdStart: false);
  }

  /// 连接成功并完成握手后更新全局状态。
  Future<DeviceStatus?> completeHandshake() async {
    final status = await _repo.performHandshake();
    if (status != null) {
      _applyConnectedStatus(status);
      await _persistFromStatus(status);
      unawaited(_syncExploreStatus());
    }
    return status;
  }

  Future<void> _syncExploreStatus() async {
    final exploreOn = await _repo.getExploreStatus();
    if (exploreOn != null) {
      state = state.copyWith(isExploreMode: exploreOn);
    }
  }

  void _applyConnectedStatus(DeviceStatus status) {
    state = state.copyWith(
      linkPhase: BleLinkPhase.connected,
      deviceStatus: status,
      isAutoReconnecting: false,
      clearError: true,
    );
  }

  Future<void> _persistFromStatus(DeviceStatus status) async {
    final remoteId = _repo.connectedRemoteId;
    if (remoteId == null) return;
    if (status.isReadyMode) {
      await _store.markPaired(
        deviceId: remoteId,
        deviceName: _repo.connectedDeviceName ?? _store.deviceName,
        lastSsid: status.wifiSsid ?? _store.lastSsid,
      );
    } else if (status.wifiSsid != null) {
      await _store.updateLastSsid(status.wifiSsid!);
    }
  }

  /// 订阅 GATT 连接状态与设备主动推送的 `DATA:mode=...`。
  void attachLinkMonitoring() {
    _linkSub?.cancel();
    _statusPushSub?.cancel();

    _linkSub = _repo.watchBleLinkState().listen((link) {
      if (link == BluetoothConnectionState.disconnected) {
        state = state.copyWith(
          linkPhase: BleLinkPhase.disconnected,
          clearStatus: true,
          isExploreMode: false,
        );
        unawaited(onBleDisconnected());
      }
    });

    _statusPushSub = _repo.watchDeviceStatusPush().listen((status) {
      if (!_repo.isConnected) return;
      _applyConnectedStatus(status);
      unawaited(_persistFromStatus(status));
    });
  }

  Future<bool> _runReconnectLoop({required bool fromColdStart}) async {
    if (_reconnectLoopRunning) return false;
    _reconnectLoopRunning = true;
    final continuous = !fromColdStart;
    if (fromColdStart) {
      state = state.copyWith(
        linkPhase: BleLinkPhase.connecting,
        isAutoReconnecting: true,
        clearError: true,
      );
    }

    var attempt = 0;
    try {
      while (_store.isPaired) {
        if (attempt > 0) {
          final delays = BleReconnectPolicy.backoffDelays;
          final delay = delays[(attempt - 1).clamp(0, delays.length - 1)];
          await Future.delayed(delay);
        }

        final ok = await _tryConnectOnce();
        if (ok) {
          attachLinkMonitoring();
          return true;
        }

        attempt++;
        state = state.copyWith(
          lastError: '请靠近 Cube-X',
          isAutoReconnecting: true,
        );

        // 冷启动：直连 + 扫描 + 四轮退避后交给手动重试页。
        if (!continuous && attempt > BleReconnectPolicy.backoffDelays.length) {
          return false;
        }
      }
      return false;
    } finally {
      _reconnectLoopRunning = false;
      if (!state.isBleConnected) {
        state = state.copyWith(isAutoReconnecting: false);
      }
    }
  }

  /// 单次回连：缓存 ID 直连 → 扫描 Cube-X → 握手。
  Future<bool> _tryConnectOnce() async {
    final deviceId = _store.deviceId;
    if (deviceId != null) {
      try {
        await _repo.connectByRemoteId(deviceId);
        final status = await completeHandshake();
        if (status != null) return true;
      } catch (_) {
        await _repo.disconnect();
      }
    }

    try {
      final scanned = await _repo.findCubeXDevice(
        timeout: BleReconnectPolicy.scanDuration,
        preferredId: deviceId,
      );
      if (scanned == null) return false;
      await _repo.connect(scanned);
      final status = await completeHandshake();
      return status != null;
    } catch (_) {
      await _repo.disconnect();
      return false;
    }
  }

  /// 用户手动重试（不清 isPaired）。
  Future<bool> manualRetry() => reconnectPairedDevice();

  Future<void> forgetDevice({bool clearWifiOnDevice = false}) async {
    _disposeSubscriptions();
    if (clearWifiOnDevice && _repo.isConnected) {
      await _repo.clearWifi();
    }
    await _repo.disconnect();
    await _store.clear();
    state = const AppConnectionState();
  }

  Future<void> toggleExplore(bool on) async {
    final res = on ? await _repo.setExploreOn() : await _repo.setExploreOff();
    if (res is BleOk) {
      state = state.copyWith(isExploreMode: on);
    }
  }

  void _disposeSubscriptions() {
    _linkSub?.cancel();
    _linkSub = null;
    _statusPushSub?.cancel();
    _statusPushSub = null;
  }
}

/// 回连退避参数（与 app-reconnect-guide §6.1 一致）。
class BleReconnectPolicy {
  static const Duration scanDuration = Duration(seconds: 5);
  static const List<Duration> backoffDelays = [
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 5),
    Duration(seconds: 10),
  ];
}

final connectionNotifierProvider =
    NotifierProvider<ConnectionNotifier, AppConnectionState>(
  ConnectionNotifier.new,
);
