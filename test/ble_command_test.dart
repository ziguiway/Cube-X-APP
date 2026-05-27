import 'package:cube_x_app/core/ble/ble_command.dart';
import 'package:cube_x_app/domain/models/ble_response.dart';
import 'package:cube_x_app/domain/models/wifi_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parse OK', () {
    expect(BleCommand.parseResponse('OK'), isA<BleOk>());
  });

  test('parse OK with page', () {
    final r = BleCommand.parseResponse('OK:3');
    expect(r, isA<BleOk>());
    expect((r as BleOk).detail, '3');
  });

  test('parse FAIL', () {
    final r = BleCommand.parseResponse('FAIL:timeout');
    expect(r, isA<BleFail>());
    expect((r as BleFail).reason, 'timeout');
  });

  test('parse SCAN_WIFI data', () {
    final r = BleCommand.parseResponse('DATA:Home,-50|Office,-70');
    final list = BleCommand.parseScanResult(r);
    expect(list.length, 2);
    expect(list[0].ssid, 'Home');
  });

  test('parse GET_WIFI connected', () {
    final r = BleCommand.parseResponse('DATA:connected,192.168.1.5');
    final s = BleCommand.parseWifiStatus(r);
    expect(s!.phase, WifiPhase.connected);
    expect(s.ipAddress, '192.168.1.5');
  });

  test('parse GET_WIFI connecting', () {
    final r = BleCommand.parseResponse('DATA:connecting');
    final s = BleCommand.parseWifiStatus(r);
    expect(s!.phase, WifiPhase.connecting);
  });

  test('parse STATUS payload', () {
    final r = BleCommand.parseResponse('DATA:1,connected,192.168.1.10,3,6');
    final s = BleCommand.parseDeviceStatus(r);
    expect(s!.bleConnected, true);
    expect(s.pageId, 3);
    expect(s.ipAddress, '192.168.1.10');
  });

  test('parse STATUS with config sub', () {
    final r = BleCommand.parseResponse('DATA:1,disconnected,,,-1,9,0');
    final s = BleCommand.parseDeviceStatus(r);
    expect(s!.stateId, 9);
    expect(s.configSubState, 0);
  });

  test('validate comma in password', () {
    expect(BleCommand.validateWifiCredentials('a', 'b,c'), isNotNull);
  });
}
