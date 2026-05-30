import 'package:cube_x_app/core/ble/ble_client.dart';
import 'package:cube_x_app/core/ble/ble_constants.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_test/flutter_test.dart';

ScanResult _result({
  String packetAdvName = '',
  String deviceAdvName = '',
  String platformName = '',
  List<Guid> serviceUuids = const [],
}) {
  final device = BluetoothDevice.fromId('00000000-0000-0000-0000-000000000001');
  return ScanResult(
    device: device,
    advertisementData: AdvertisementData(
      advName: packetAdvName,
      txPowerLevel: null,
      appearance: null,
      connectable: true,
      manufacturerData: const {},
      serviceData: const {},
      serviceUuids: serviceUuids,
    ),
    rssi: -55,
    timeStamp: DateTime.now(),
  );
}

void main() {
  test('matchesCubeX uses advertised packet name on iOS-style scan results', () {
    final result = _result(packetAdvName: 'Cube-X');
    expect(BleClient.matchesCubeX(result), isTrue);
    expect(BleClient.advertisedName(result), 'Cube-X');
  });

  test('matchesCubeX matches service uuid in advertisement', () {
    final result = _result(serviceUuids: [BleUuids.service]);
    expect(BleClient.matchesCubeX(result), isTrue);
  });

  test('matchesCubeX rejects unrelated devices', () {
    final result = _result(packetAdvName: 'Other-BLE-Device');
    expect(BleClient.matchesCubeX(result), isFalse);
  });
}
