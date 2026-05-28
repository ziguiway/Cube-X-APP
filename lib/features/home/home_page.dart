import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../design/colors.dart';
import '../../design/components.dart';
import '../../design/decorations.dart';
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

  Future<void> _onRefresh() async {
    await _fetchStatus();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(deviceRepositoryProvider);
    final deviceName = repo.connectedDeviceName ?? 'Cube-X';
    final status = _status;
    final isConnected = status?.bleConnected ?? false;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppMeshBackground(
        child: SafeArea(
          child: RefreshIndicator(
            color: AppColors.accent,
            backgroundColor: AppColors.cardBackground,
            onRefresh: _onRefresh,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppPageHeader(
                            title: '控制台',
                            subtitle: '实时设备状态一览',
                            trailing: ConnectionBadge(active: isConnected),
                          ),
                          _DeviceHeroCard(
                            deviceName: deviceName,
                            status: status,
                            isConnected: isConnected,
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: constraints.maxHeight * 0.42,
                            child: _buildGrid(status),
                          ),
                          const SizedBox(height: 12),
                          _buildFooter(status),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGrid(DeviceStatus? status) {
    final pageLabel = status?.pageLabel ?? '--';
    final stateLabel = status?.stateLabel ?? '--';
    final wifiLabel = status?.wifiLabel ?? '--';
    final bleLabel = status?.bleLabel ?? '--';
    final online = status != null && !(status.isPlaceholder);

    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.12,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        DataCard(
          label: '页面',
          value: pageLabel,
          subtitle: stateLabel,
          icon: Icons.dashboard_customize_outlined,
          iconTint: AppColors.primary,
          iconBackground: AppColors.surfaceMuted,
        ),
        DataCard(
          label: 'WiFi',
          value: wifiLabel,
          subtitle: status?.wifiConnected == true && status?.ipAddress != null
              ? status!.ipAddress
              : null,
          icon: Icons.wifi_rounded,
          iconTint: AppColors.info,
          iconBackground: AppColors.infoSoft,
          valueColor: status?.wifiConnected == true
              ? AppColors.success
              : AppColors.textPrimary,
        ),
        DataCard(
          label: '蓝牙',
          value: bleLabel,
          icon: Icons.bluetooth_rounded,
          iconTint: AppColors.primary,
          iconBackground: AppColors.accentSoft,
          valueColor: status?.bleConnected == true
              ? AppColors.success
              : AppColors.textPrimary,
        ),
        DataCard(
          label: '状态',
          value: online ? '在线' : '离线',
          icon: Icons.bolt_rounded,
          iconTint: online ? AppColors.success : AppColors.textMuted,
          iconBackground:
              online ? AppColors.successSoft : AppColors.surfaceMuted,
          valueColor: online ? AppColors.success : AppColors.textMuted,
        ),
      ],
    );
  }

  Widget _buildFooter(DeviceStatus? status) {
    final pageLabel = status?.pageLabel ?? '--';
    final wifiPhase = status?.wifiPhase.name ?? 'disconnected';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: AppDecorations.card(elevated: false).copyWith(
        color: AppColors.cardBackground.withOpacity(0.82),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              '当前页面 · $pageLabel',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'WiFi · $wifiPhase',
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _DeviceHeroCard extends StatelessWidget {
  const _DeviceHeroCard({
    required this.deviceName,
    required this.status,
    required this.isConnected,
  });

  final String deviceName;
  final DeviceStatus? status;
  final bool isConnected;

  @override
  Widget build(BuildContext context) {
    final ip = status?.ipAddress;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppDecorations.heroPanel,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.accent.withOpacity(0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(0.22),
                      Colors.white.withOpacity(0.06),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.25)),
                ),
                child: const Icon(
                  Icons.view_in_ar_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      deviceName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ip ?? '等待设备上报 IP',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ip != null
                            ? AppColors.onPrimaryMuted
                            : Colors.white.withOpacity(0.45),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(isConnected ? 0.18 : 0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(isConnected ? 0.3 : 0.12),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StatusDot(active: isConnected),
                    const SizedBox(width: 6),
                    Text(
                      isConnected ? '在线' : '离线',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
