import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ble/ble_client.dart';
import '../storage/device_pairing_store.dart';
import '../../data/cube_device_repository.dart';
import '../../domain/repositories/device_repository.dart';

final bleClientProvider = Provider<BleClient>((ref) {
  final client = BleClient();
  ref.onDispose(() => client.disconnect());
  return client;
});

final deviceRepositoryProvider = Provider<DeviceRepository>((ref) {
  return CubeDeviceRepository(ref.watch(bleClientProvider));
});

/// 在 [main] 中通过 `overrideWithValue` 注入已加载的实例。
final devicePairingStoreProvider = Provider<DevicePairingStore>(
  (ref) => throw UnimplementedError('DevicePairingStore not initialized'),
);
