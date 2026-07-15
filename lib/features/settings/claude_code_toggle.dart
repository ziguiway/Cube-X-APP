import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../design/colors.dart';
import '../../design/components.dart';
import '../../domain/models/ble_response.dart';
import '../../providers.dart';

class ClaudeCodeToggle extends ConsumerStatefulWidget {
  const ClaudeCodeToggle({super.key});

  @override
  ConsumerState<ClaudeCodeToggle> createState() => _ClaudeCodeToggleState();
}

class _ClaudeCodeToggleState extends ConsumerState<ClaudeCodeToggle> {
  bool _enabled = false;
  bool _loading = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  Future<void> _sync() async {
    final repository = ref.read(deviceRepositoryProvider);
    if (!repository.isConnected) {
      if (mounted) setState(() => _loading = false);
      return;
    }

    try {
      final enabled = await repository.getClaudeCodeEnabled();
      if (!mounted) return;
      setState(() {
        _enabled = enabled ?? false;
        _loading = false;
        _error = enabled == null ? '当前固件暂不支持此功能' : null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '读取状态失败';
      });
    }
  }

  Future<void> _toggle(bool enabled) async {
    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      final response = await ref
          .read(deviceRepositoryProvider)
          .setClaudeCodeEnabled(enabled);
      if (!mounted) return;
      setState(() {
        _sending = false;
        if (response is BleFail) {
          _error = response.reason;
        } else {
          _enabled = enabled;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = '设置失败，请检查设备连接';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final connected = ref.watch(
      connectionNotifierProvider.select((state) => state.isBleConnected),
    );

    return AppCard(
      child: Row(
        children: [
          const MetricIconBadge(
            icon: Icons.terminal_rounded,
            tint: AppColors.primary,
            background: AppColors.lavenderSoft,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Claude Code',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _error ?? '在 OLED 上显示实时工作状态',
                  style: TextStyle(
                    color: _error == null
                        ? AppColors.textSecondary
                        : AppColors.warning,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          if (_loading || _sending)
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Switch.adaptive(
              key: const Key('claude-code-switch'),
              value: _enabled,
              onChanged: connected ? _toggle : null,
            ),
        ],
      ),
    );
  }
}
