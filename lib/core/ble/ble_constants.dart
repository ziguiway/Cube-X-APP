import 'package:flutter_blue_plus/flutter_blue_plus.dart';

/// 与固件 hardware/bluetooth.h 一致
class BleUuids {
  static final Guid service = Guid('4fafc201-1fb5-459e-8fcc-c5c9c331914b');
  static final Guid characteristic =
      Guid('beb5483e-36e1-4688-b7f5-ea07361b26a8');
  static const String deviceNamePrefix = 'Cube-X';
}

/// 与固件 app_config.h CFG_PAGE_ID_* 一致
class PageIds {
  static const int time = 0;
  static const int crypto = 1;
  static const int weather = 2;
  static const int market = 3;
  static const int expression = 4;
  static const int smartHome = 5;
}

class BleTimeouts {
  static const Duration immediate = Duration(seconds: 3);
  static const Duration handshakeWait = Duration(milliseconds: 500);
  static const Duration directConnect = Duration(milliseconds: 1500);
  static const Duration reconnectScan = Duration(seconds: 5);
  static const List<Duration> reconnectBackoff = [
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 5),
    Duration(seconds: 10),
  ];
  static const Duration wifiScanFirst = Duration(seconds: 5);
  static const Duration wifiScanNext = Duration(seconds: 15);
  static const Duration wifiConnectPoll = Duration(seconds: 2);
  static const Duration wifiConnectMax = Duration(seconds: 20);

  @Deprecated('Use BleTimeouts.immediate')
  static const Duration command = immediate;
}

class MotorDirections {
  static const forward = 'FWD';
  static const backward = 'BWD';
  static const left = 'LEFT';
  static const right = 'RIGHT';
  static const stop = 'STOP';
}

class ExpressionMoods {
  static const happy = 'happy';
  static const tired = 'tired';
  static const angry = 'angry';
  static const dflt = 'default';
}

class ExpressionAnims {
  static const blink = 'blink';
  static const confused = 'confused';
  static const laugh = 'laugh';
}

class ExploreCommands {
  static const on = 'EXPLORE:ON';
  static const off = 'EXPLORE:OFF';
  static const status = 'EXPLORE:STATUS';
}

class EyePositions {
  static const n = 'n';
  static const ne = 'ne';
  static const e = 'e';
  static const se = 'se';
  static const s = 's';
  static const sw = 'sw';
  static const w = 'w';
  static const nw = 'nw';
  static const dflt = 'default';

  static const left = e;
  static const right = w;
}
