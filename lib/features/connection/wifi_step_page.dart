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
  WifiAp? _selected;
  bool _loading = true;
  bool _provisioning = false;
  String? _error;

  @override
  void initState() {
    super.initState();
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
    });
    try {
      final repo = ref.read(deviceRepositoryProvider);
      final list = await repo.scanWifi();
      if (!mounted) return;
      setState(() {
        _aps = list;
        _loading = false;
        if (list.isNotEmpty) _selected = list.first;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '扫描 WiFi 失败: $e';
      });
    }
  }

  String get _ssid =>
      _manualSsidController.text.trim().isNotEmpty
          ? _manualSsidController.text.trim()
          : (_selected?.ssid ?? '');

  Future<void> _provision() async {
    final ssid = _ssid;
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
          _buildManualSsidField(),
          const SizedBox(height: 12),
          _buildPasswordField(),
          const SizedBox(height: 24),
          AppButton(
            label: '开始配网',
            onPressed: _provisioning ? null : _provision,
          ),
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
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (_aps.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          '未扫描到 WiFi，可手动输入 SSID',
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
        ..._aps.map((ap) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                child: InkWell(
                  onTap: () => setState(() => _selected = ap),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            _selected == ap ? Icons.check_circle : Icons.wifi,
                            color: _selected == ap
                                ? AppColors.accent
                                : AppColors.primary,
                            size: 20,
                          ),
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
                                    ?.copyWith(
                                      color: AppColors.textMuted,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildManualSsidField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '手动输入 SSID',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textMuted,
                letterSpacing: 1.0,
              ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _manualSsidController,
          decoration: InputDecoration(
            hintText: '隐藏网络可在此填写',
            hintStyle: TextStyle(color: AppColors.textMuted),
            filled: true,
            fillColor: AppColors.cardBackground,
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
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'WiFi 密码',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textMuted,
                letterSpacing: 1.0,
              ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _passwordController,
          obscureText: true,
          decoration: InputDecoration(
            hintText: '输入 WiFi 密码',
            hintStyle: TextStyle(color: AppColors.textMuted),
            filled: true,
            fillColor: AppColors.cardBackground,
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
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }
}
