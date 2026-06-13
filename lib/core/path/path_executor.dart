import 'dart:async';

import '../../domain/repositories/device_repository.dart';
import 'path_sampler.dart';

/// 路径执行引擎，按序发送电机指令序列。
class PathExecutor {
  PathExecutor({
    required this.repository,
    required this.commands,
    required this.speed,
    this.onProgress,
    this.onComplete,
    this.onError,
  });

  final DeviceRepository repository;
  final List<MotorCommand> commands;
  final int speed;
  final void Function(int stepIndex, int totalSteps)? onProgress;
  final void Function()? onComplete;
  final void Function(String error)? onError;

  bool _cancelled = false;
  bool get isRunning => !_cancelled;

  void cancel() {
    _cancelled = true;
    repository.stopMotor();
  }

  Future<void> execute() async {
    for (var i = 0; i < commands.length; i++) {
      if (_cancelled) break;

      final cmd = commands[i];
      onProgress?.call(i, commands.length);

      if (cmd.isStop) {
        await repository.stopMotor();
        continue;
      }

      if (!repository.isConnected) {
        onError?.call('设备已断开');
        return;
      }

      await _executeTimedCommand(cmd.direction, speed, cmd.durationMs);
    }

    if (!_cancelled) {
      onProgress?.call(commands.length, commands.length);
      onComplete?.call();
    }
  }

  Future<void> _executeTimedCommand(
    String direction,
    int speed,
    int durationMs,
  ) async {
    await repository.sendMotorCommand(direction, speed);

    const keepAlive = Duration(milliseconds: 800);
    final sw = Stopwatch()..start();

    while (sw.elapsedMilliseconds < durationMs && !_cancelled) {
      final remaining = durationMs - sw.elapsedMilliseconds;
      final waitMs = keepAlive.inMilliseconds.clamp(0, remaining).toInt();
      if (waitMs <= 0) break;
      await Future<void>.delayed(Duration(milliseconds: waitMs));
      if (_cancelled) break;
      await repository.sendMotorCommand(direction, speed);
    }
    sw.stop();
  }
}
