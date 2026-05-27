import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/ble/ble_client.dart';
import 'data/cube_device_repository.dart';
import 'domain/repositories/device_repository.dart';

final bleClientProvider = Provider<BleClient>((ref) {
  final client = BleClient();
  ref.onDispose(() => client.disconnect());
  return client;
});

final deviceRepositoryProvider = Provider<DeviceRepository>((ref) {
  return CubeDeviceRepository(ref.watch(bleClientProvider));
});
