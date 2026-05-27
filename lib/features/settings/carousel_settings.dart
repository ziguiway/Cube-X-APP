import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ble/ble_constants.dart';
import '../../design/colors.dart';
import '../../design/components.dart';
import '../../domain/models/ble_response.dart';
import '../../domain/models/carousel_config.dart';
import '../../providers.dart';

class CarouselSettings extends ConsumerStatefulWidget {
  const CarouselSettings({super.key});

  @override
  ConsumerState<CarouselSettings> createState() => _CarouselSettingsState();
}

class _CarouselSettingsState extends ConsumerState<CarouselSettings> {
  CarouselMode _mode = CarouselMode.rotate;
  int _fixedPageId = PageIds.time;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  static const _pageOptions = <int, String>{
    PageIds.time: '时钟',
    PageIds.crypto: '加密货币',
    PageIds.weather: '天气',
    PageIds.market: '行情',
    PageIds.expression: '表情',
  };

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(deviceRepositoryProvider);
      final config = await repo.getCarouselConfig();
      if (!mounted) return;
      if (config != null) {
        setState(() {
          _mode = config.mode;
          _fixedPageId = config.fixedPageId ?? PageIds.time;
          _loading = false;
        });
      } else {
        setState(() {
          _loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '加载轮播配置失败: $e';
      });
    }
  }

  Future<void> _save() async {
    final config = _mode == CarouselMode.rotate
        ? const CarouselConfig(mode: CarouselMode.rotate)
        : CarouselConfig(mode: CarouselMode.fixed, fixedPageId: _fixedPageId);

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repo = ref.read(deviceRepositoryProvider);
      final res = await repo.setCarouselMode(config.toCommand);
      if (!mounted) return;
      if (res is BleFail) {
        setState(() {
          _saving = false;
          _error = res.reason;
        });
      } else {
        setState(() => _saving = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('轮播配置已保存')),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = '保存失败: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('轮播配置'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: AppColors.accent),
                      ),
                    ),
                  const SectionLabel(text: '轮播模式'),
                  const SizedBox(height: 12),
                  _buildModeToggle(),
                  const SizedBox(height: 24),
                  if (_mode == CarouselMode.fixed) ...[
                    const SectionLabel(text: '固定页面'),
                    const SizedBox(height: 12),
                    _buildPageSelector(),
                    const SizedBox(height: 24),
                  ],
                  AppButton(
                    label: '保存',
                    onPressed: _saving ? null : _save,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildModeToggle() {
    return AppCard(
      child: SegmentedButton<CarouselMode>(
        segments: const [
          ButtonSegment(
            value: CarouselMode.rotate,
            label: Text('循环'),
          ),
          ButtonSegment(
            value: CarouselMode.fixed,
            label: Text('固定'),
          ),
        ],
        selected: {_mode},
        onSelectionChanged: (selected) {
          setState(() => _mode = selected.first);
        },
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.accent;
            }
            return AppColors.cardBackground;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white;
            }
            return AppColors.textPrimary;
          }),
        ),
      ),
    );
  }

  Widget _buildPageSelector() {
    return AppCard(
      child: DropdownButton<int>(
        value: _fixedPageId,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        items: _pageOptions.entries
            .map(
              (e) => DropdownMenuItem<int>(
                value: e.key,
                child: Text(e.value),
              ),
            )
            .toList(),
        onChanged: (value) {
          if (value != null) {
            setState(() => _fixedPageId = value);
          }
        },
      ),
    );
  }
}
