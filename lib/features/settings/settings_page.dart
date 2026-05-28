import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ble/ble_constants.dart';
import '../../design/colors.dart';
import '../../design/components.dart';
import '../../domain/models/device_status.dart';
import '../../providers.dart';
import '../connection/wifi_step_page.dart';
import 'carousel_settings.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  static const String protocolVersion = '1.0';
  static const String appVersion = '1.0.0';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(_deviceStatusProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('设置'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          _buildWifiSection(context),
          const SizedBox(height: 12),
          _buildCarouselSection(context),
          const SizedBox(height: 12),
          _buildDeviceInfoSection(context, statusAsync),
          const SizedBox(height: 12),
          _buildAboutSection(context),
        ],
      ),
    );
  }

  Widget _buildWifiSection(BuildContext context) {
    return AppCard(
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.wifi, color: AppColors.primary, size: 20),
        ),
        title: const Text(
          'WiFi 配网',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: const Text(
          '重新配置设备 WiFi 连接',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: AppColors.textMuted,
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const WifiStepPage()),
          );
        },
      ),
    );
  }

  Widget _buildCarouselSection(BuildContext context) {
    return AppCard(
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.view_carousel,
            color: AppColors.primary,
            size: 20,
          ),
        ),
        title: const Text(
          '轮播配置',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: const Text(
          '设置页面轮播模式',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: AppColors.textMuted,
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CarouselSettings()),
          );
        },
      ),
    );
  }

  Widget _buildDeviceInfoSection(
    BuildContext context,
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
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
            error: (e, _) => Text(
              '加载失败: $e',
              style: const TextStyle(color: AppColors.accent),
            ),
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
          icon: Icons.bluetooth,
          label: 'BLE 状态',
          value: status.bleLabel,
          active: status.bleConnected,
        ),
        const Divider(height: 1, color: AppColors.divider),
        _buildStatusRow(
          context,
          icon: Icons.wifi,
          label: 'WiFi 状态',
          value: status.wifiLabel,
          active: status.wifiConnected,
        ),
        const Divider(height: 1, color: AppColors.divider),
        _buildStatusRow(
          context,
          icon: Icons.language,
          label: 'IP 地址',
          value: status.ipAddress ?? '--',
          active: status.ipAddress != null,
        ),
        const Divider(height: 1, color: AppColors.divider),
        _buildStatusRow(
          context,
          icon: Icons.pages,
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
          Icon(icon, size: 18, color: AppColors.textMuted),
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
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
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
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Provider that fetches device status from the repository.
final _deviceStatusProvider = FutureProvider<DeviceStatus?>((ref) async {
  final repo = ref.watch(deviceRepositoryProvider);
  return repo.getDeviceStatus();
});
