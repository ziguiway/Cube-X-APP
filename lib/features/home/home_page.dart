import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../design/colors.dart';
import '../../design/decorations.dart';
import '../../design/soft_companion_widgets.dart';
import '../../domain/models/device_status.dart';
import '../../providers.dart';
import 'data_card.dart';
import 'device_snapshot.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  DeviceStatus? _status;
  DateTime? _refreshedAt;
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
    final cached = ref.read(connectionNotifierProvider).deviceStatus;
    DeviceStatus? status;
    if (repo.isConnected) {
      status = await repo.getDeviceStatus();
    }
    status ??= cached;
    if (mounted) {
      setState(() {
        _status = status;
        _refreshedAt = DateTime.now();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(deviceRepositoryProvider);
    final snapshot = DeviceSnapshot.from(
      connectedDeviceName: repo.connectedDeviceName,
      phoneLinked: repo.isConnected,
      status: _status,
      refreshedAt: _refreshedAt,
    );
    final status = _status;
    final bleOnline = snapshot.isBleOnline;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppMeshBackground(
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: AppColors.accent,
            backgroundColor: AppColors.cardBackground,
            onRefresh: _fetchStatus,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                const SliverToBoxAdapter(
                  child: ScGreetingHeader(title: '我的小方块'),
                ),
                SliverToBoxAdapter(
                  child: ScMascotHero(
                    deviceName: snapshot.deviceName,
                    statusLabel: snapshot.headline,
                    subtitle: status?.heroNetworkLine,
                    online: bleOnline,
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.05,
                    ),
                    delegate: SliverChildListDelegate([
                      DataCard(
                        label: '当前页面',
                        value: status?.pageLabel ?? '--',
                        icon: Icons.smartphone_rounded,
                        iconBackground: AppColors.lavenderSoft,
                        iconTint: AppColors.lavender,
                      ),
                      DataCard(
                        label: 'WiFi',
                        value: status?.wifiLabel ?? '--',
                        subtitle: status?.wifiSubtitle,
                        icon: Icons.wifi_rounded,
                        iconBackground: AppColors.infoSoft,
                        iconTint: AppColors.info,
                        valueColor: status?.wifiConnected == true
                            ? AppColors.success
                            : AppColors.textPrimary,
                      ),
                      DataCard(
                        label: '蓝牙',
                        value: status?.bleLabel ?? '--',
                        icon: Icons.bluetooth_rounded,
                        iconBackground: AppColors.accentSoft,
                        iconTint: AppColors.accent,
                        valueColor: status?.bleConnected == true
                            ? AppColors.success
                            : AppColors.textPrimary,
                      ),
                      DataCard(
                        label: '状态',
                        value: bleOnline ? '在线' : '离线',
                        icon: Icons.bolt_rounded,
                        iconBackground: AppColors.successSoft,
                        iconTint: AppColors.mint,
                        valueColor: bleOnline
                            ? AppColors.success
                            : AppColors.textMuted,
                      ),
                    ]),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: ScSectionLabel(text: '还想知道什么？'),
                ),
                SliverToBoxAdapter(
                  child: ScGroupedList(
                    children: [
                      ScListRow(
                        label: 'Wi-Fi',
                        value: snapshot.wifiConnection.value,
                        valueColor: snapshot.wifiConnection.ok
                            ? AppColors.success
                            : null,
                        leading: const Text('📶', style: TextStyle(fontSize: 18)),
                        leadingBackground: AppColors.infoSoft,
                      ),
                      ScListRow(
                        label: '蓝牙',
                        value: snapshot.phoneConnection.value,
                        valueColor: snapshot.phoneConnection.ok
                            ? AppColors.success
                            : null,
                        leading: const Text('🔵', style: TextStyle(fontSize: 18)),
                        leadingBackground: AppColors.lavenderSoft,
                      ),
                      ScListRow(
                        label: '健康状态',
                        value: _healthListLabel(snapshot),
                        valueColor: _healthListColor(snapshot),
                        leading: const Text('💚', style: TextStyle(fontSize: 18)),
                        leadingBackground: AppColors.successSoft,
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _healthListLabel(DeviceSnapshot snapshot) {
  return switch (snapshot.health) {
    DeviceHealth.ready => '棒棒的',
    DeviceHealth.syncPending => '同步中',
    DeviceHealth.connecting => '连接中',
    DeviceHealth.provisioning => '配网中',
    DeviceHealth.needsAttention => '留意一下',
    DeviceHealth.offline => '再看看',
    DeviceHealth.loading => '读取中',
  };
}

Color? _healthListColor(DeviceSnapshot snapshot) {
  return switch (snapshot.health) {
    DeviceHealth.ready || DeviceHealth.syncPending => AppColors.success,
    DeviceHealth.connecting || DeviceHealth.provisioning => AppColors.warning,
    _ => null,
  };
}

