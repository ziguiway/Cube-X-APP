import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class ScannedDevice {
  const ScannedDevice({
    required this.device,
    required this.name,
    required this.rssi,
  });

  final BluetoothDevice device;
  final String name;
  final int rssi;

  String get id => device.remoteId.str;
}
