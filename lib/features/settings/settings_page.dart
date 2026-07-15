import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/ble/ble_constants.dart';
import '../../core/connection/connection_notifier.dart';
import '../../design/colors.dart';
import '../../design/components.dart';
import '../../design/decorations.dart';
import '../../design/soft_companion_widgets.dart';
import '../../domain/models/device_status.dart';
import '../../providers.dart';
import 'brightness_settings.dart';
import 'carousel_settings.dart';
import 'claude_code_toggle.dart';
import 'explore_settings.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  static const String protocolVersion = '1.0';
  static const String appVersion = '1.0.0';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(_deviceStatusProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppMeshBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              const ScPageHeader(
                title: '设置',
                subtitle: '网络、轮播和小秘密',
              ),
              AppCard(
                child: AppListTile(
                  icon: Icons.wifi_rounded,
                  title: 'WiFi 配网',
                  subtitle: '重新配置设备 WiFi 连接',
                  iconTint: AppColors.info,
                  iconBackground: AppColors.infoSoft,
                  onTap: () => context.push('/wifi-setup'),
                ),
              ),
              const SizedBox(height: 12),
              const ClaudeCodeToggle(),
              const SizedBox(height: 12),
              AppCard(
                child: AppListTile(
                  icon: Icons.view_carousel_rounded,
                  title: '轮播配置',
                  subtitle: '设置页面轮播模式',
                  iconTint: AppColors.primary,
                  iconBackground: AppColors.accentSoft,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CarouselSettings(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: AppListTile(
                  icon: Icons.brightness_6_rounded,
                  title: '屏幕亮度',
                  subtitle: '调节 OLED 屏幕亮度',
                  iconTint: AppColors.accent,
                  iconBackground: AppColors.accentSoft,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const BrightnessSettings(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: AppListTile(
                  icon: Icons.explore_rounded,
                  title: '探索模式',
                  subtitle: '调整自由探索的速度、时间和表情',
                  iconTint: AppColors.mint,
                  iconBackground: AppColors.lavenderSoft,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ExploreSettings(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              _buildDeviceInfoSection(context, ref, statusAsync),
              const SizedBox(height: 12),
              _buildDeviceActions(context, ref),
              const SizedBox(height: 12),
              _buildAboutSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceInfoSection(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<DeviceStatus?> statusAsync,
  ) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(text: '设备信息'),
          const SizedBox(height: 12),
          statusAsync.when(
            data: (status) => _buildStatusRows(context, status),
            loading: () {
              final cached = ref.watch(connectionNotifierProvider).deviceStatus;
              if (cached != null) {
                return _buildStatusRows(context, cached);
              }
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            },
            error: (e, _) {
              final cached = ref.watch(connectionNotifierProvider).deviceStatus;
              if (cached != null) {
                return _buildStatusRows(context, cached);
              }
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  '未连接设备',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRows(BuildContext context, DeviceStatus? status) {
    if (status == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text(
          '未获取到设备状态',
          style: TextStyle(color: AppColors.textMuted),
        ),
      );
    }
    return Column(
      children: [
        _buildStatusRow(
          context,
          icon: Icons.bluetooth_rounded,
          label: 'BLE 状态',
          value: status.bleLabel,
          active: status.bleConnected,
        ),
        const Divider(height: 1, color: AppColors.divider),
        _buildStatusRow(
          context,
          icon: Icons.wifi_rounded,
          label: 'WiFi 状态',
          value: status.wifiLabel,
          active: status.wifiConnected,
        ),
        const Divider(height: 1, color: AppColors.divider),
        _buildStatusRow(
          context,
          icon: Icons.language_rounded,
          label: 'IP 地址',
          value: status.ipAddress ?? '--',
          active: status.ipAddress != null,
        ),
        const Divider(height: 1, color: AppColors.divider),
        _buildStatusRow(
          context,
          icon: Icons.dashboard_customize_outlined,
          label: '当前页面',
          value: status.pageLabel,
          active: true,
        ),
      ],
    );
  }

  Widget _buildStatusRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required bool active,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          MetricIconBadge(
            icon: icon,
            tint: active ? AppColors.primary : AppColors.textMuted,
            background: active ? AppColors.surfaceMuted : AppColors.background,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
          StatusDot(active: active),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              color: active ? AppColors.textPrimary : AppColors.textMuted,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceActions(BuildContext context, WidgetRef ref) {
    return AppCard(
      child: Column(
        children: [
          AppListTile(
            icon: Icons.link_off_rounded,
            title: '忘记设备',
            subtitle: '清除本机配对记录，可选清除设备 WiFi',
            iconTint: AppColors.warning,
            iconBackground: AppColors.warningSoft,
            onTap: () => _confirmForgetDevice(context, ref),
          ),
          const Divider(height: 1, color: AppColors.divider),
          AppListTile(
            icon: Icons.restart_alt_rounded,
            title: '恢复出厂',
            subtitle: '设备恢复初始状态（需二次确认）',
            iconTint: AppColors.accent,
            iconBackground: AppColors.accentSoft,
            onTap: () => _confirmFactoryReset(context, ref),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmForgetDevice(BuildContext context, WidgetRef ref) async {
    final clearWifi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('忘记设备'),
        content: const Text('是否同时在设备上清除 WiFi 凭据？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('仅清 App'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('同时清 WiFi'),
          ),
        ],
      ),
    );
    if (clearWifi == null || !context.mounted) return;
    await ref
        .read(connectionNotifierProvider.notifier)
        .forgetDevice(clearWifiOnDevice: clearWifi);
    if (!context.mounted) return;
    context.go('/connect');
  }

  Future<void> _confirmFactoryReset(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('恢复出厂'),
        content: const Text('此操作不可撤销，确定继续？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('确定'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final repo = ref.read(deviceRepositoryProvider);
    if (repo.isConnected) {
      await repo.factoryReset();
    }
    await ref.read(connectionNotifierProvider.notifier).forgetDevice();
    if (!context.mounted) return;
    context.go('/connect');
  }

  Widget _buildAboutSection(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(text: '关于'),
          const SizedBox(height: 12),
          _buildInfoRow('协议版本', protocolVersion),
          const Divider(height: 1, color: AppColors.divider),
          _buildInfoRow('App 版本', appVersion),
          const Divider(height: 1, color: AppColors.divider),
          _buildInfoRow('BLE 服务 UUID', BleUuids.service.str128),
          const Divider(height: 1, color: AppColors.divider),
          _buildInfoRow('特征值 UUID', BleUuids.characteristic.str128),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 连接状态变化时自动刷新；未连接时回退到握手缓存的 [DeviceStatus]。
final _deviceStatusProvider =
    FutureProvider.autoDispose<DeviceStatus?>((ref) async {
  ref.watch(connectionNotifierProvider.select((s) => s.linkPhase));
  final cached = ref.read(connectionNotifierProvider).deviceStatus;
  final repo = ref.read(deviceRepositoryProvider);

  if (!repo.isConnected) {
    return cached;
  }

  final fresh = await repo.getDeviceStatus();
  return fresh ?? cached;
});
