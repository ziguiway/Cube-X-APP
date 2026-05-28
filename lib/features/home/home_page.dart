import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../design/colors.dart';
import '../../design/components.dart';
import '../../domain/models/device_status.dart';
import '../../providers.dart';
import 'data_card.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  DeviceStatus? _status;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _fetchStatus();
    _pollTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _fetchStatus(),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchStatus() async {
    final repo = ref.read(deviceRepositoryProvider);
    final status = await repo.getDeviceStatus();
    if (mounted) {
      setState(() => _status = status);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(deviceRepositoryProvider);
    final deviceName = repo.connectedDeviceName ?? 'Cube-X';
    final status = _status;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, deviceName, status),
              const SizedBox(height: 24),
              Expanded(child: _buildGrid(context, status)),
              const SizedBox(height: 16),
              _buildFooter(context, status),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    String deviceName,
    DeviceStatus? status,
  ) {
    final isConnected = status?.bleConnected ?? false;
    final ip = status?.ipAddress;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                deviceName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              if (ip != null) ...[
                const SizedBox(height: 4),
                Text(
                  ip,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                ),
              ],
            ],
          ),
        ),
        StatusDot(active: isConnected),
      ],
    );
  }

  Widget _buildGrid(BuildContext context, DeviceStatus? status) {
    final pageLabel = status?.pageLabel ?? '--';
    final stateLabel = status?.stateLabel ?? '--';
    final wifiLabel = status?.wifiLabel ?? '--';
    final bleLabel = status?.bleLabel ?? '--';

    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        DataCard(label: '页面', value: pageLabel, subtitle: stateLabel),
        DataCard(label: 'WiFi', value: wifiLabel),
        DataCard(label: '蓝牙', value: bleLabel),
        DataCard(
          label: '状态',
          value: status != null ? '在线' : '离线',
          valueColor: status != null ? AppColors.success : AppColors.textMuted,
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context, DeviceStatus? status) {
    final pageLabel = status?.pageLabel ?? '--';
    final wifiPhase = status?.wifiPhase.name ?? 'disconnected';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '当前: $pageLabel',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
        Text(
          'WiFi: $wifiPhase',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textMuted,
              ),
        ),
      ],
    );
  }
}
