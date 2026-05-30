import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

class BlePermissions {
  static String get deniedMessage {
    if (Platform.isIOS) {
      return '需要蓝牙权限才能找小伙伴';
    }
    return '需要蓝牙与定位权限才能找小伙伴';
  }

  static Future<bool> request() async {
    if (Platform.isIOS) {
      var status = await Permission.bluetooth.status;
      if (status.isGranted || status.isLimited) {
        return true;
      }
      if (status.isPermanentlyDenied) {
        return false;
      }
      status = await Permission.bluetooth.request();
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

  static Future<bool> openSettingsIfNeeded() async {
    if (Platform.isIOS) {
      final status = await Permission.bluetooth.status;
      if (status.isPermanentlyDenied) {
        return openAppSettings();
      }
    }
    return openAppSettings();
  }
}
