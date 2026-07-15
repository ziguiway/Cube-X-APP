import 'package:cube_x_app/core/ble/ble_client.dart';
import 'package:cube_x_app/core/ble/ble_command.dart';
import 'package:cube_x_app/domain/models/ble_response.dart';
import 'package:cube_x_app/domain/models/carousel_config.dart';
import 'package:cube_x_app/domain/models/device_mode.dart';
import 'package:cube_x_app/domain/models/device_status.dart';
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

  test('parse STATUS payload (legacy)', () {
    final r = BleCommand.parseResponse('DATA:1,connected,192.168.1.10,3,6');
    final s = BleCommand.parseDeviceStatus(r);
    expect(s!.bleConnected, true);
    expect(s.wifiConnected, true);
    expect(s.pageId, 3);
    expect(s.ipAddress, '192.168.1.10');
    expect(s.deviceMode, DeviceMode.ready);
  });

  test('parse STATUS payload (mode=ready)', () {
    final r = BleCommand.parseResponse(
      'DATA:mode=ready,wifi=connected,ble=connected,ip=192.168.1.8,ssid=MyHome,page=2,carousel=rotate',
    );
    final s = BleCommand.parseDeviceStatus(r);
    expect(s!.isReadyMode, isTrue);
    expect(s.wifiConnected, isTrue);
    expect(s.pageId, 2);
    expect(s.wifiSsid, 'MyHome');
    expect(s.carousel, 'rotate');
  });

  test('parse STATUS payload (mode=setup)', () {
    final r = BleCommand.parseResponse('DATA:mode=setup,wifi=none');
    final s = BleCommand.parseDeviceStatus(r);
    expect(s!.isSetupMode, isTrue);
    expect(s.wifiPhase, WifiPhase.disconnected);
  });

  test('DeviceStatus.withWifi prefers GET_WIFI', () {
    const status = DeviceStatus(
      deviceMode: DeviceMode.ready,
      bleConnected: true,
      wifiPhase: WifiPhase.disconnected,
      pageId: 2,
      stateId: 5,
    );
    const wifi = WifiStatus(
      phase: WifiPhase.connected,
      ipAddress: '192.168.1.8',
    );
    final merged = status.withWifi(wifi);
    expect(merged.wifiConnected, true);
    expect(merged.ipAddress, '192.168.1.8');
    expect(merged.pageId, 2);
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

  test('motor forward command', () {
    expect(BleCommand.motor('FWD', 80), 'FWD:80');
  });

  test('motor stop command', () {
    expect(BleCommand.motor('STOP', 0), 'STOP:0');
  });

  test('set expression command', () {
    expect(BleCommand.setExpression('happy'), 'SET_EXPR:happy');
  });

  test('trigger animation command', () {
    expect(BleCommand.triggerAnimation('blink'), 'EXPR_ANIM:blink');
  });

  test('set eye position command', () {
    expect(BleCommand.setEyePosition('e'), 'EXPR_POS:e');
  });

  test('get carousel command', () {
    expect(BleCommand.getCarousel(), 'GET_CAROUSEL');
  });

  test('send info command', () {
    expect(BleCommand.sendInfo('title', 'content'), 'INFO:title,content');
  });

  test('parse carousel data rotate with order and dwell', () {
    final r = BleCommand.parseResponse('DATA:rotate,3,2,1,0,15000');
    final c = BleCommand.parseCarouselConfig(r);
    expect(c, isNotNull);
    expect(c!.mode, CarouselMode.rotate);
    expect(c.pageOrder, [3, 2, 1, 0]);
    expect(c.uniformDwellMs, 15000);
  });

  test('parse carousel data rotate per-page dwell', () {
    final r = BleCommand.parseResponse(
      'DATA:rotate,3,2,1,0,10000,5000,15000,20000',
    );
    final c = BleCommand.parseCarouselConfig(r);
    expect(c!.pageOrder, [3, 2, 1, 0]);
    expect(c.dwellMs, [10000, 5000, 15000, 20000]);
    expect(c.hasUniformDwell, isFalse);
  });

  test('parse carousel data fixed with list', () {
    final r = BleCommand.parseResponse('DATA:fixed,0,3,2,1,0,15000');
    final c = BleCommand.parseCarouselConfig(r);
    expect(c, isNotNull);
    expect(c!.mode, CarouselMode.fixed);
    expect(c.fixedPageId, 0);
    expect(c.pageOrder, [3, 2, 1, 0]);
  });

  test('parse carousel data fixed legacy', () {
    final r = BleCommand.parseResponse('DATA:fixed,2');
    final c = BleCommand.parseCarouselConfig(r);
    expect(c!.mode, CarouselMode.fixed);
    expect(c.fixedPageId, 2);
  });

  test('parse OK scanning is not final wifi data', () {
    final r = BleCommand.parseResponse('OK:scanning');
    expect(r, isA<BleOk>());
    expect(acceptDataOrFail(r), isFalse);
  });

  test('parse connect_failed', () {
    final r = BleCommand.parseResponse('DATA:connect_failed');
    final s = BleCommand.parseWifiStatus(r);
    expect(s!.phase, WifiPhase.failed);
  });

  test('parse empty scan data', () {
    final r = BleCommand.parseResponse('DATA:');
    final list = BleCommand.parseScanResult(r);
    expect(list, isEmpty);
  });

  test('unknown response is fail', () {
    final r = BleCommand.parseResponse('GARBAGE');
    expect(r, isA<BleFail>());
  });

  test('device status placeholder', () {
    expect(DeviceStatus.placeholder.isPlaceholder, isTrue);
    expect(DeviceStatus.placeholder.pageLabel, contains('固件'));
  });

  test('claude code switch commands', () {
    expect(BleCommand.getClaudeCodeEnabled(), 'GET_CLAUDE_CODE');
    expect(BleCommand.setClaudeCodeEnabled(true), 'SET_CLAUDE_CODE:ON');
    expect(BleCommand.setClaudeCodeEnabled(false), 'SET_CLAUDE_CODE:OFF');
  });

  test('parse claude code switch state', () {
    expect(
      BleCommand.parseClaudeCodeEnabled(
        BleCommand.parseResponse('DATA:on'),
      ),
      isTrue,
    );
    expect(
      BleCommand.parseClaudeCodeEnabled(
        BleCommand.parseResponse('DATA:off'),
      ),
      isFalse,
    );
  });
}
