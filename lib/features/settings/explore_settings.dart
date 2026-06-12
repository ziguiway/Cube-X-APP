import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../design/colors.dart';
import '../../design/components.dart';
import '../../design/decorations.dart';
import '../../design/soft_companion_widgets.dart';
import '../../domain/models/ble_response.dart';
import '../../domain/models/explore_config.dart';
import '../../providers.dart';

/// 探索模式参数配置页。
class ExploreSettings extends ConsumerStatefulWidget {
  const ExploreSettings({super.key});

  @override
  ConsumerState<ExploreSettings> createState() => _ExploreSettingsState();
}

class _ExploreSettingsState extends ConsumerState<ExploreSettings> {
  // Speed
  bool _fixedSpeed = true;
  int _speedMin = ExploreDefaults.speedMin;
  int _speedMax = ExploreDefaults.speedMax;

  // Look duration
  double _lookMinMs = ExploreDefaults.lookMinMs.toDouble();
  double _lookMaxMs = ExploreDefaults.lookMaxMs.toDouble();

  // Move duration
  double _moveMinMs = ExploreDefaults.moveMinMs.toDouble();
  double _moveMaxMs = ExploreDefaults.moveMaxMs.toDouble();

  // Mood
  String _mood = ExploreDefaults.mood;

  // Confused chance
  int _confusedChance = ExploreDefaults.confusedChance;

  ExploreConfig? _loadedConfig;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  ExploreConfig get _draftConfig => ExploreConfig(
        speedMin: _speedMin,
        speedMax: _fixedSpeed ? _speedMin : _speedMax,
        lookMinMs: _lookMinMs.round(),
        lookMaxMs: _lookMaxMs.round(),
        moveMinMs: _moveMinMs.round(),
        moveMaxMs: _moveMaxMs.round(),
        mood: _mood,
        confusedChance: _confusedChance,
      );

  bool get _isDirty => _loadedConfig != null && _draftConfig != _loadedConfig;

  bool get _isConnected => ref.read(deviceRepositoryProvider).isConnected;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadConfig());
  }

  void _applyConfig(ExploreConfig config) {
    _fixedSpeed = config.isFixedSpeed;
    _speedMin = config.speedMin;
    _speedMax = config.speedMax;
    _lookMinMs = config.lookMinMs.toDouble();
    _lookMaxMs = config.lookMaxMs.toDouble();
    _moveMinMs = config.moveMinMs.toDouble();
    _moveMaxMs = config.moveMaxMs.toDouble();
    _mood = config.mood;
    _confusedChance = config.confusedChance;
  }

  Future<void> _loadConfig() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    ExploreConfig? config;
    try {
      if (_isConnected) {
        config = await ref.read(deviceRepositoryProvider).getExploreConfig();
      }
    } catch (_) {
      // ignore, use defaults
    }

    if (!mounted) return;
    if (config != null) {
      setState(() {
        _applyConfig(config!);
        _loadedConfig = config;
        _loading = false;
      });
    } else {
      setState(() {
        _loadedConfig = const ExploreConfig();
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    if (!_isConnected) {
      setState(() => _error = '请先连接 Cube-X');
      return;
    }

    final config = _draftConfig;
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final res =
          await ref.read(deviceRepositoryProvider).applyExploreConfig(config);
      if (!mounted) return;
      if (res is BleFail) {
        setState(() {
          _saving = false;
          _error = res.reason;
        });
        return;
      }

      setState(() {
        _saving = false;
        _loadedConfig = config;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('探索参数已更新：速度 ${config.formatSpeed()}'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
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
                    : RefreshIndicator(
                        color: AppColors.accent,
                        onRefresh: _loadConfig,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                          children: [
                            if (!connected) _buildOfflineBanner(),
                            if (_error != null) _buildErrorBanner(_error!),
                            _buildPreviewCard(),
                            const ScSectionLabel(text: '移动速度'),
                            const SizedBox(height: 8),
                            _buildSpeedSection(),
                            const SizedBox(height: 20),
                            const ScSectionLabel(text: '看方向时间'),
                            const SizedBox(height: 8),
                            _buildLookSection(),
                            const SizedBox(height: 20),
                            const ScSectionLabel(text: '移动时间'),
                            const SizedBox(height: 8),
                            _buildMoveSection(),
                            const SizedBox(height: 20),
                            const ScSectionLabel(text: '探索表情'),
                            const SizedBox(height: 8),
                            _buildMoodSection(),
                            const SizedBox(height: 20),
                            const ScSectionLabel(text: '困惑概率'),
                            const SizedBox(height: 8),
                            _buildConfusedSection(),
                          ],
                        ),
                      ),
              ),
              _buildBottomBar(connected),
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
            child: ScPageHeader(
              title: '探索模式',
              subtitle: '调整 Cube-X 自由探索的行为参数',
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
                '未连接设备，可先编辑，连上后再应用',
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

  Widget _buildPreviewCard() {
    final draft = _draftConfig;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: ScSoftCard(
        title: '当前配置',
        subtitle:
            '速度 ${draft.formatSpeed()} · 看 ${draft.formatLookSeconds()} · 走 ${draft.formatMoveSeconds()}',
        child: Row(
          children: [
            const CubeMascot(size: 56, animate: true),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '探索中的小方块',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '表情 ${draft.moodLabel} · ${draft.confusedChance}% 概率困惑',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpeedSection() {
    return ScSoftCard(
      title: '移动速度',
      subtitle: _fixedSpeed ? '固定速度' : '随机范围内取值',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                _fixedSpeed ? '$_speedMin%' : '$_speedMin–$_speedMax%',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              ScPresetChip(
                label: '固定',
                selected: _fixedSpeed,
                onTap: () => setState(() {
                  _fixedSpeed = true;
                  _speedMax = _speedMin;
                }),
              ),
              const SizedBox(width: 8),
              ScPresetChip(
                label: '范围',
                selected: !_fixedSpeed,
                onTap: () => setState(() {
                  _fixedSpeed = false;
                  if (_speedMax <= _speedMin) {
                    _speedMax = (_speedMin + 10).clamp(0, 100);
                  }
                }),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_fixedSpeed) ...[
            Slider(
              value: _speedMin.toDouble(),
              min: 5,
              max: 60,
              divisions: 11,
              activeColor: AppColors.accent,
              onChanged: (v) => setState(() {
                _speedMin = v.round();
                _speedMax = _speedMin;
              }),
            ),
          ] else ...[
            Row(
              children: [
                const Text('慢',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                Expanded(
                  child: RangeSlider(
                    values: RangeValues(
                      _speedMin.toDouble(),
                      _speedMax.toDouble(),
                    ),
                    min: 5,
                    max: 60,
                    divisions: 11,
                    activeColor: AppColors.accent,
                    onChanged: (v) => setState(() {
                      _speedMin = v.start.round();
                      _speedMax = v.end.round();
                    }),
                  ),
                ),
                const Text('快',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
              ],
            ),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in [10, 15, 20, 30])
                ChoiceChip(
                  label: Text('$s%'),
                  selected: _fixedSpeed
                      ? _speedMin == s
                      : (_speedMin <= s && _speedMax >= s),
                  onSelected: (_) => setState(() {
                    if (_fixedSpeed) {
                      _speedMin = s;
                      _speedMax = s;
                    } else {
                      _speedMin = s;
                      _speedMax = (s + 10).clamp(0, 60);
                    }
                  }),
                  selectedColor: AppColors.accentSoft,
                  labelStyle: TextStyle(
                    color: (_fixedSpeed
                            ? _speedMin == s
                            : (_speedMin <= s && _speedMax >= s))
                        ? AppColors.accent
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLookSection() {
    return ScSoftCard(
      title: '看方向时间',
      subtitle: '每次停下后看不同方向的停留时间',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                _draftConfig.formatLookSeconds(),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              const Text(
                '2–30s',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Text('短',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
              Expanded(
                child: RangeSlider(
                  values: RangeValues(_lookMinMs, _lookMaxMs),
                  min: 2000,
                  max: 30000,
                  divisions: 28,
                  activeColor: AppColors.accent,
                  onChanged: (v) => setState(() {
                    _lookMinMs = v.start;
                    _lookMaxMs = v.end;
                  }),
                ),
              ),
              const Text('长',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in [
                (5000, 18000, '默认'),
                (3000, 10000, '短'),
                (8000, 25000, '长'),
                (2000, 30000, '极长'),
              ])
                ChoiceChip(
                  label: Text(entry.$3),
                  selected: _lookMinMs == entry.$1 && _lookMaxMs == entry.$2,
                  onSelected: (_) => setState(() {
                    _lookMinMs = entry.$1.toDouble();
                    _lookMaxMs = entry.$2.toDouble();
                  }),
                  selectedColor: AppColors.accentSoft,
                  labelStyle: TextStyle(
                    color: (_lookMinMs == entry.$1 && _lookMaxMs == entry.$2)
                        ? AppColors.accent
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMoveSection() {
    return ScSoftCard(
      title: '移动时间',
      subtitle: '每次移动的持续时间',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                _draftConfig.formatMoveSeconds(),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              const Text(
                '0.3–5s',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Text('短',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
              Expanded(
                child: RangeSlider(
                  values: RangeValues(_moveMinMs, _moveMaxMs),
                  min: 300,
                  max: 5000,
                  divisions: 47,
                  activeColor: AppColors.accent,
                  onChanged: (v) => setState(() {
                    _moveMinMs = v.start;
                    _moveMaxMs = v.end;
                  }),
                ),
              ),
              const Text('长',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in [
                (800, 2500, '默认'),
                (500, 1500, '短'),
                (1500, 4000, '长'),
                (300, 5000, '极长'),
              ])
                ChoiceChip(
                  label: Text(entry.$3),
                  selected: _moveMinMs == entry.$1 && _moveMaxMs == entry.$2,
                  onSelected: (_) => setState(() {
                    _moveMinMs = entry.$1.toDouble();
                    _moveMaxMs = entry.$2.toDouble();
                  }),
                  selectedColor: AppColors.accentSoft,
                  labelStyle: TextStyle(
                    color: (_moveMinMs == entry.$1 && _moveMaxMs == entry.$2)
                        ? AppColors.accent
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMoodSection() {
    return ScSoftCard(
      title: '探索表情',
      subtitle: '探索时小方块的心情',
      child: Row(
        children: [
          for (final m in ExploreConfig.moodOptions)
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _mood = m),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.only(
                    right: m != ExploreConfig.moodOptions.last ? 8 : 0,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: _mood == m
                        ? AppColors.accentSoft
                        : AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _mood == m ? AppColors.accent : AppColors.divider,
                      width: _mood == m ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        ExploreConfig.moodEmoji(m),
                        style: const TextStyle(fontSize: 28),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        ExploreConfig(mood: m).moodLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _mood == m
                              ? AppColors.accent
                              : AppColors.textPrimary,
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

  Widget _buildConfusedSection() {
    return ScSoftCard(
      title: '困惑概率',
      subtitle: '每次转向时触发困惑动画的概率',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                '$_confusedChance%',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                _confusedChance == 0 ? '从不困惑' : '偶尔困惑',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          Slider(
            value: _confusedChance.toDouble(),
            min: 0,
            max: 100,
            divisions: 20,
            activeColor: AppColors.accent,
            onChanged: (v) => setState(() => _confusedChance = v.round()),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in [0, 5, 15, 30, 50])
                ChoiceChip(
                  label: Text(c == 0 ? '从不' : '$c%'),
                  selected: _confusedChance == c,
                  onSelected: (_) => setState(() => _confusedChance = c),
                  selectedColor: AppColors.accentSoft,
                  labelStyle: TextStyle(
                    color: _confusedChance == c
                        ? AppColors.accent
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(bool connected) {
    final canSave =
        connected && !_saving && (_isDirty || _loadedConfig == null);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground.withOpacity(0.92),
        border: const Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_isDirty)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  '有未保存的更改',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            AppButton(
              label: _saving ? '正在应用…' : (connected ? '应用到 Cube-X' : '请先连接设备'),
              onPressed: canSave ? _save : null,
            ),
          ],
        ),
      ),
    );
  }
}
