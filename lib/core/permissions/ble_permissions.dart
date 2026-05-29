import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

class BlePermissions {
  static Future<bool> request() async {
    if (Platform.isIOS) {
      final status = await Permission.bluetooth.request();
      return status.isGranted || status.isLimited;
    }

    if (!Platform.isAndroid) {
      return false;
    }

    final scan = await Permission.bluetoothScan.request();
    final connect = await Permission.bluetoothConnect.request();

    if (scan.isGranted && connect.isGranted) {
      return true;
    }

    // Android 11 及以下扫描 BLE 常需定位权限
    final location = await Permission.locationWhenInUse.request();
    return location.isGranted || (scan.isGranted && connect.isGranted);
  }
}
