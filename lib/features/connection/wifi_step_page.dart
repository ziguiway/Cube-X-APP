import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../design/colors.dart';
import '../../design/components.dart';
import '../../domain/models/ble_response.dart';
import '../../domain/models/wifi_ap.dart';
import '../../providers.dart';
import 'waiting_page.dart';

class WifiStepPage extends ConsumerStatefulWidget {
  const WifiStepPage({super.key});

  @override
  ConsumerState<WifiStepPage> createState() => _WifiStepPageState();
}

class _WifiStepPageState extends ConsumerState<WifiStepPage> {
  final _passwordController = TextEditingController();
  final _manualSsidController = TextEditingController();
  List<WifiAp> _aps = [];
  WifiAp? _expandedAp;
  bool _manualExpanded = false;
  bool _loading = true;
  bool _provisioning = false;
  bool _obscurePassword = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _manualSsidController.addListener(() {
      if (_manualExpanded && mounted) setState(() {});
    });
    _loadScan();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _manualSsidController.dispose();
    super.dispose();
  }

  Future<void> _loadScan() async {
    setState(() {
      _loading = true;
      _error = null;
      _expandedAp = null;
      _manualExpanded = false;
      _passwordController.clear();
    });
    try {
      final repo = ref.read(deviceRepositoryProvider);
      final list = await repo.scanWifi();
      if (!mounted) return;
      setState(() {
        _aps = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '扫描 WiFi 失败: $e';
      });
    }
  }

  void _toggleAp(WifiAp ap) {
    setState(() {
      if (_expandedAp?.ssid == ap.ssid) {
        _expandedAp = null;
      } else {
        _expandedAp = ap;
        _manualExpanded = false;
        _passwordController.clear();
      }
      _error = null;
    });
  }

  void _toggleManual() {
    setState(() {
      _manualExpanded = !_manualExpanded;
      if (_manualExpanded) {
        _expandedAp = null;
        _passwordController.clear();
      }
      _error = null;
    });
  }

  Future<void> _provision(String ssid) async {
    final pass = _passwordController.text;
    if (ssid.isEmpty) {
      setState(() => _error = '请选择或输入 WiFi');
      return;
    }
    setState(() {
      _provisioning = true;
      _error = null;
    });
    try {
      final repo = ref.read(deviceRepositoryProvider);
      final res = await repo.provisionWifi(ssid, pass);
      if (!mounted) return;
      if (res is BleOk) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => WaitingPage(ssid: ssid),
          ),
        );
      } else if (res is BleFail) {
        setState(() => _error = res.reason);
      } else {
        setState(() => _error = '未知响应');
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _provisioning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildProgressBar(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text(
              'C',
              style: TextStyle(
                color: AppColors.accent,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'WiFi 配网',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            '第 2 步 / 共 2 步',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _error!,
                style: const TextStyle(color: AppColors.accent),
              ),
            ),
          _buildWifiList(),
          const SizedBox(height: 16),
          _buildManualNetworkTile(),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: _loading ? null : _loadScan,
              child: const Text(
                '重新扫描 WiFi',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWifiList() {
    if (_loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text(
                '设备扫描 WiFi 中（约 3–10 秒）…',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }
    if (_aps.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          '未扫描到 WiFi，可使用下方「其他网络」手动输入',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '可用网络',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textMuted,
                letterSpacing: 1.0,
              ),
        ),
        const SizedBox(height: 8),
        ..._aps.map(_buildApTile),
      ],
    );
  }

  Widget _buildApTile(WifiAp ap) {
    final expanded = _expandedAp?.ssid == ap.ssid;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        child: Column(
          children: [
            InkWell(
              onTap: () => _toggleAp(ap),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(
                      _wifiSignalIcon(ap.rssi),
                      color: expanded ? AppColors.accent : AppColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ap.ssid,
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${ap.rssi} dBm',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      expanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: expanded
                  ? _buildConnectPanel(ap.ssid)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManualNetworkTile() {
    final manualSsid = _manualSsidController.text.trim();
    return AppCard(
      child: Column(
        children: [
          InkWell(
            onTap: _toggleManual,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.add, color: AppColors.primary, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '其他网络',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                  Text(
                    '隐藏网络',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _manualExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: _manualExpanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _manualSsidController,
                          decoration: _inputDecoration('网络名称 (SSID)'),
                        ),
                        const SizedBox(height: 12),
                        _buildConnectPanel(
                          manualSsid,
                          connectEnabled: manualSsid.isNotEmpty,
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectPanel(String ssid, {bool? connectEnabled}) {
    final canConnect = connectEnabled ?? ssid.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            autofocus: true,
            decoration: _passwordDecoration(),
            onSubmitted: canConnect && !_provisioning
                ? (_) => _provision(ssid)
                : null,
          ),
          const SizedBox(height: 12),
          AppButton(
            label: _provisioning ? '连接中…' : '连接',
            onPressed:
                canConnect && !_provisioning ? () => _provision(ssid) : null,
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textMuted),
      filled: true,
      fillColor: AppColors.background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.accent),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }

  InputDecoration _passwordDecoration() {
    return _inputDecoration('密码').copyWith(
      suffixIcon: IconButton(
        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
        icon: Icon(
          _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          color: AppColors.textMuted,
        ),
      ),
    );
  }

  IconData _wifiSignalIcon(int rssi) {
    if (rssi >= -55) return Icons.wifi;
    if (rssi >= -70) return Icons.wifi_2_bar;
    return Icons.wifi_1_bar;
  }
}
