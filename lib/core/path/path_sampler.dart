import 'dart:math';

import '../ble/ble_constants.dart';
import '../../domain/models/path_point.dart';

/// 从采样点序列生成电机指令。
List<MotorCommand> pathToMotorCommands(
  List<PathPoint> points, {
  required int speed,
  double degreesPerSecond = 180.0,
  double pixelsPerSecond = 200.0,
}) {
  if (points.length < 2) return const [];

  final commands = <MotorCommand>[];
  double heading = points.first.heading;

  for (var i = 1; i < points.length; i++) {
    final pt = points[i];
    final prev = points[i - 1];
    final dist = (pt.position - prev.position).distance;
    final targetHeading = pt.heading;

    var angleDelta = targetHeading - heading;
    while (angleDelta > pi) { angleDelta -= 2 * pi; }
    while (angleDelta < -pi) { angleDelta += 2 * pi; }

    final absAngle = angleDelta.abs();
    if (absAngle > 0.087) {
      final direction =
          angleDelta > 0 ? MotorDirections.left : MotorDirections.right;
      final durationMs =
          (absAngle / (degreesPerSecond * pi / 180) * 1000).round();
      commands.add(MotorCommand(
        direction: direction,
        durationMs: durationMs.clamp(100, 3000),
      ));
    }

    final forwardMs = (dist / pixelsPerSecond * 1000).round();
    if (forwardMs > 30) {
      commands.add(MotorCommand(
        direction: MotorDirections.forward,
        durationMs: forwardMs.clamp(80, 5000),
      ));
    }

    heading = targetHeading;
  }

  commands.add(
    const MotorCommand(direction: MotorDirections.stop, durationMs: 0),
  );
  return commands;
}

/// 从单个新采样点生成一步实时指令。
({List<MotorCommand> commands, double newHeading}) realtimeStep(
  PathPoint prev,
  PathPoint next,
  double currentHeading, {
  required int speed,
  double degreesPerSecond = 180.0,
  double pixelsPerSecond = 200.0,
}) {
  final commands = <MotorCommand>[];
  final dist = (next.position - prev.position).distance;
  final targetHeading = next.heading;

  var angleDelta = targetHeading - currentHeading;
  while (angleDelta > pi) { angleDelta -= 2 * pi; }
  while (angleDelta < -pi) { angleDelta += 2 * pi; }

  final absAngle = angleDelta.abs();
  if (absAngle > 0.087) {
    final direction =
        angleDelta > 0 ? MotorDirections.left : MotorDirections.right;
    final durationMs =
        (absAngle / (degreesPerSecond * pi / 180) * 1000).round();
    commands.add(MotorCommand(
      direction: direction,
      durationMs: durationMs.clamp(100, 3000),
    ));
  }

  final forwardMs = (dist / pixelsPerSecond * 1000).round();
  if (forwardMs > 30) {
    commands.add(MotorCommand(
      direction: MotorDirections.forward,
      durationMs: forwardMs.clamp(80, 5000),
    ));
  }

  return (commands: commands, newHeading: targetHeading);
}

/// 电机指令。
class MotorCommand {
  const MotorCommand({required this.direction, required this.durationMs});

  final String direction;
  final int durationMs;

  bool get isStop => direction == MotorDirections.stop;
}
