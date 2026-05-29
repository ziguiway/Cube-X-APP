import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/storage/device_pairing_store.dart';
import 'providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final pairingStore = await DevicePairingStore.create();

  runApp(
    ProviderScope(
      overrides: [
        devicePairingStoreProvider.overrideWithValue(pairingStore),
      ],
      child: const CubeXApp(),
    ),
  );
}
