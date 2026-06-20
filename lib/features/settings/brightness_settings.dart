import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../design/colors.dart';
import '../../design/components.dart';
import '../../design/decorations.dart';
import '../../domain/models/ble_response.dart';
import '../../providers.dart';

class BrightnessSettings extends ConsumerStatefulWidget {
  const BrightnessSettings({super.key});

  @override
  ConsumerState<BrightnessSettings> createState() =>
      _BrightnessSettingsState();
}

class _BrightnessSettingsState extends ConsumerState<BrightnessSettings> {
  int _brightness = 80;
  bool _loading = true;
  bool _sending = false;
  String? _error;

  Timer? _debounce;

  static const _presets = [
    (20, '暗', Icons.dark_mode_rounded),
    (50, '中', Icons.brightness_medium_rounded),
    (80, '亮', Icons.brightness_high_rounded),
    (100, '最亮', Icons.light_mode_rounded),
  ];

  bool get _isConnected => ref.read(deviceRepositoryProvider).isConnected;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncBrightness());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _syncBrightness() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      if (_isConnected) {
        final value =
            await ref.read(deviceRepositoryProvider).getBrightness();
        if (!mounted) return;
        if (value != null) {
          setState(() {
            _brightness = value.clamp(0, 100);
            _loading = false;
          });
          return;
        }
      }
    } catch (_) {
      // ignore, use default
    }

    if (!mounted) return;
    setState(() => _loading = false);
  }

  void _onSliderChanged(double value) {
    setState(() => _brightness = value.round());
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () {
      _sendBrightness(_brightness);
    });
  }

  void _onSliderChangeEnd(double value) {
    _debounce?.cancel();
    _sendBrightness(value.round());
  }

  Future<void> _sendBrightness(int percent) async {
    if (!_isConnected) {
      setState(() => _error = '请先连接 Cube-X');
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      final res = await ref
          .read(deviceRepositoryProvider)
          .setBrightness(percent.clamp(0, 100));
      if (!mounted) return;
      if (res is BleFail) {
        setState(() {
          _sending = false;
          _error = res.reason;
        });
        return;
      }
      setState(() => _sending = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = '设置失败: $e';
      });
    }
  }

  void _applyPreset(int value) {
    setState(() => _brightness = value);
    _debounce?.cancel();
    _sendBrightness(value);
  }

  IconData _brightnessIcon(int value) {
    if (value <= 20) return Icons.dark_mode_rounded;
    if (value <= 50) return Icons.brightness_medium_rounded;
    if (value <= 80) return Icons.brightness_high_rounded;
    return Icons.light_mode_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final connected = ref.watch(
      connectionNotifierProvider.select((s) => s.isBleConnected),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppMeshBackground(
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(context),
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.accent,
                        ),
                      )
                    : ListView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                        children: [
                          if (!connected) _buildOfflineBanner(),
                          if (_error != null) _buildErrorBanner(_error!),
                          _buildBrightnessCard(),
                          const SizedBox(height: 20),
                          const SectionLabel(text: '快捷档位'),
                          const SizedBox(height: 8),
                          _buildPresetsCard(),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
            color: AppColors.textPrimary,
            tooltip: '返回',
          ),
          const Expanded(
            child: AppPageHeader(
              title: '屏幕亮度',
              subtitle: '调节 OLED 屏幕亮度（0-100%）',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfflineBanner() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.warningSoft,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          children: [
            Icon(Icons.bluetooth_disabled_rounded,
                size: 20, color: AppColors.warning),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                '未连接设备，连上后可调节亮度',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        message,
        style: const TextStyle(color: AppColors.accent, fontSize: 13),
      ),
    );
  }

  Widget _buildBrightnessCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                _brightnessIcon(_brightness),
                size: 28,
                color: AppColors.accent,
              ),
              const SizedBox(width: 12),
              Text(
                '$_brightness%',
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              if (_sending)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.accent,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Text(
                '暗',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: AppColors.accent,
                    inactiveTrackColor: AppColors.sliderTrack,
                    thumbColor: AppColors.accent,
                    overlayColor: AppColors.accent.withOpacity(0.12),
                    trackHeight: 6,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 10),
                    overlayShape:
                        const RoundSliderOverlayShape(overlayRadius: 20),
                  ),
                  child: Slider(
                    value: _brightness.toDouble(),
                    min: 0,
                    max: 100,
                    divisions: 20,
                    onChanged: _onSliderChanged,
                    onChangeEnd: _onSliderChangeEnd,
                  ),
                ),
              ),
              const Text(
                '亮',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPresetsCard() {
    return AppCard(
      child: Row(
        children: [
          for (final (value, label, icon) in _presets)
            Expanded(
              child: GestureDetector(
                onTap: () => _applyPreset(value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.only(
                    right: value != _presets.last.$1 ? 8 : 0,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: _brightness == value
                        ? AppColors.accentSoft
                        : AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _brightness == value
                          ? AppColors.accent
                          : AppColors.divider,
                      width: _brightness == value ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        icon,
                        size: 28,
                        color: _brightness == value
                            ? AppColors.accent
                            : AppColors.textMuted,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _brightness == value
                              ? AppColors.accent
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$value%',
                        style: TextStyle(
                          fontSize: 11,
                          color: _brightness == value
                              ? AppColors.accent
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
