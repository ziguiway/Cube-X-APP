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
}

class BleTimeouts {
  static const Duration command = Duration(seconds: 3);
  static const Duration wifiConnectPoll = Duration(seconds: 2);
  static const Duration wifiConnectMax = Duration(seconds: 20);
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

class EyePositions {
  static const left = 'e';
  static const right = 'w';
  static const dflt = 'default';
}
