import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ble/ble_constants.dart';
import '../../design/colors.dart';
import '../../design/components.dart';
import '../../design/decorations.dart';
import '../../design/soft_companion_widgets.dart';
import '../../domain/models/ble_response.dart';
import '../../domain/models/carousel_config.dart';
import '../../domain/models/carousel_page_catalog.dart';
import '../../providers.dart';

/// 轮播模式、顺序与停留时间配置。
class CarouselSettings extends ConsumerStatefulWidget {
  const CarouselSettings({super.key});

  @override
  ConsumerState<CarouselSettings> createState() => _CarouselSettingsState();
}

class _CarouselSettingsState extends ConsumerState<CarouselSettings> {
  CarouselMode _mode = CarouselMode.rotate;
  int _fixedPageId = PageIds.time;
  List<int> _pageOrder = List<int>.from(CarouselDefaults.pageOrder);
  int _uniformDwellMs = CarouselDefaults.dwellMs;
  bool _perPageDwell = false;
  List<int> _perPageDwellMs = [];

  CarouselConfig? _loadedConfig;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  static const _dwellPresets = <int>[
    5000,
    10000,
    15000,
    30000,
    60000,
  ];

  CarouselConfig get _draftConfig {
    final dwell = _perPageDwell && _perPageDwellMs.length == _pageOrder.length
        ? List<int>.from(_perPageDwellMs)
        : <int>[_uniformDwellMs];
    return CarouselConfig(
      mode: _mode,
      fixedPageId: _mode == CarouselMode.fixed ? _fixedPageId : null,
      pageOrder: List<int>.from(_pageOrder),
      dwellMs: dwell,
    );
  }

  bool get _isDirty =>
      _loadedConfig != null && _draftConfig != _loadedConfig;

  bool get _isConnected => ref.read(deviceRepositoryProvider).isConnected;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadConfig());
  }

  void _applyConfig(CarouselConfig config) {
    _mode = config.mode;
    _fixedPageId = config.fixedPageId ?? PageIds.time;
    _pageOrder = List<int>.from(config.pageOrder);
    _perPageDwell = !config.hasUniformDwell;
    if (_perPageDwell) {
      _perPageDwellMs = List<int>.from(config.expandedDwellMs);
    } else {
      _uniformDwellMs = config.uniformDwellMs;
      _perPageDwellMs = [];
    }
    _syncPerPageDwellLengths();
  }

  void _syncPerPageDwellLengths() {
    if (!_perPageDwell) return;
    if (_perPageDwellMs.length == _pageOrder.length) return;
    _perPageDwellMs = List.generate(
      _pageOrder.length,
      (i) => i < _perPageDwellMs.length
          ? _perPageDwellMs[i]
          : _uniformDwellMs,
    );
  }

  Future<void> _loadConfig() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    CarouselConfig? config;
    try {
      if (_isConnected) {
        config = await ref.read(deviceRepositoryProvider).getCarouselConfig();
      }
      config ??= _configFromConnectionStatus();
    } catch (e) {
      config = _configFromConnectionStatus();
      if (config == null && mounted) {
        setState(() => _error = '暂时读不到配置，可手动选择后保存');
      }
    }

    if (!mounted) return;
    if (config != null) {
      setState(() {
        _applyConfig(config!);
        _loadedConfig = config;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  CarouselConfig? _configFromConnectionStatus() {
    final raw = ref.read(connectionNotifierProvider).deviceStatus?.carousel;
    if (raw == null || raw.isEmpty) return null;
    return CarouselConfig.fromDataPayload(raw);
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
          await ref.read(deviceRepositoryProvider).applyCarouselConfig(config);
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
          content: Text('已应用：${_previewLabel(config)}'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  String _previewLabel([CarouselConfig? config]) {
    final c = config ?? _draftConfig;
    if (c.mode == CarouselMode.fixed) {
      return '固定「${CarouselPageCatalog.label(c.fixedPageId ?? PageIds.time)}」';
    }
    final order = c.pageOrder.map(CarouselPageCatalog.label).join(' → ');
    final dwell = c.hasUniformDwell
        ? '每页 ${c.formatDwellSeconds()}'
        : '各页时长不同';
    return '$order · $dwell';
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final id = _pageOrder.removeAt(oldIndex);
      _pageOrder.insert(newIndex, id);
      _syncPerPageDwellLengths();
    });
  }

  void _removePage(int id) {
    if (_pageOrder.length <= 1) return;
    setState(() {
      _pageOrder.remove(id);
      _syncPerPageDwellLengths();
    });
  }

  void _addPage(int id) {
    if (_pageOrder.contains(id)) return;
    setState(() {
      _pageOrder.add(id);
      _syncPerPageDwellLengths();
    });
  }

  List<CarouselPageInfo> get _availableToAdd => CarouselPageCatalog.all
      .where((p) => !_pageOrder.contains(p.id))
      .toList();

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
                        child: CircularProgressIndicator(color: AppColors.accent),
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
                            const ScSectionLabel(text: '怎么展示'),
                            const SizedBox(height: 8),
                            _buildModeCards(),
                            if (_mode == CarouselMode.rotate) ...[
                              const SizedBox(height: 20),
                              const ScSectionLabel(text: '轮播顺序'),
                              const SizedBox(height: 4),
                              const Text(
                                '长按拖动调整顺序',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _buildOrderList(),
                              if (_availableToAdd.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                _buildAddPagesRow(),
                              ],
                              const SizedBox(height: 20),
                              _buildDwellSection(),
                            ],
                            AnimatedCrossFade(
                              firstChild: const SizedBox.shrink(),
                              secondChild: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const SizedBox(height: 20),
                                  const ScSectionLabel(text: '固定哪一页'),
                                  const SizedBox(height: 8),
                                  _buildPageGrid(),
                                ],
                              ),
                              crossFadeState: _mode == CarouselMode.fixed
                                  ? CrossFadeState.showSecond
                                  : CrossFadeState.showFirst,
                              duration: const Duration(milliseconds: 220),
                            ),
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
              title: '轮播配置',
              subtitle: '顺序、速度与展示模式',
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
        title: '当前效果',
        subtitle: _previewLabel(),
        child: Row(
          children: [
            const CubeMascot(size: 56, animate: true),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _mode == CarouselMode.rotate ? '循环模式' : '固定模式',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _mode == CarouselMode.rotate
                        ? draft.pageOrder
                            .map(CarouselPageCatalog.label)
                            .join(' → ')
                        : '屏幕会一直停在「${CarouselPageCatalog.label(_fixedPageId)}」',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                      height: 1.45,
                    ),
                  ),
                  if (_mode == CarouselMode.rotate) ...[
                    const SizedBox(height: 4),
                    Text(
                      draft.hasUniformDwell
                          ? '每页停留 ${draft.formatDwellSeconds()}'
                          : '各页停留时间不同',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeCards() {
    return Column(
      children: [
        _ModeCard(
          selected: _mode == CarouselMode.rotate,
          emoji: '🔁',
          title: '自动轮播',
          subtitle: '按顺序切换，可自定义顺序与停留',
          onTap: () => setState(() => _mode = CarouselMode.rotate),
        ),
        const SizedBox(height: 10),
        _ModeCard(
          selected: _mode == CarouselMode.fixed,
          emoji: '📌',
          title: '固定一页',
          subtitle: '只显示选中的内容，轮播表仍保留',
          onTap: () => setState(() => _mode = CarouselMode.fixed),
        ),
      ],
    );
  }

  Widget _buildOrderList() {
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: _pageOrder.length,
      onReorder: _onReorder,
      itemBuilder: (context, index) {
        final id = _pageOrder[index];
        final info = CarouselPageCatalog.info(id);
        final dwellLabel = _perPageDwell && index < _perPageDwellMs.length
            ? _draftConfig.formatDwellSeconds(_perPageDwellMs[index])
            : null;
        return _OrderRow(
          key: ValueKey('page-$id-$index'),
          index: index,
          emoji: info.emoji,
          label: info.label,
          dwellLabel: dwellLabel,
          canRemove: _pageOrder.length > 1,
          onRemove: () => _removePage(id),
        );
      },
    );
  }

  Widget _buildAddPagesRow() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final page in _availableToAdd)
          ActionChip(
            avatar: Text(page.emoji, style: const TextStyle(fontSize: 16)),
            label: Text('添加 ${page.label}'),
            onPressed: () => _addPage(page.id),
            backgroundColor: AppColors.cardBackground,
            side: const BorderSide(color: AppColors.divider),
          ),
      ],
    );
  }

  Widget _buildDwellSection() {
    return ScSoftCard(
      title: '停留时间',
      subtitle: _perPageDwell
          ? '设备返回了各页不同时长，保存时将原样写回'
          : '每一页显示多久再切到下一页',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_perPageDwell) ...[
            Row(
              children: [
                Text(
                  _draftConfig.formatDwellSeconds(_uniformDwellMs),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                const Text(
                  '1s–10min',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            Slider(
              value: _uniformDwellMs.toDouble(),
              min: CarouselDefaults.minDwellMs.toDouble(),
              max: 120000,
              divisions: 119,
              activeColor: AppColors.accent,
              label: _draftConfig.formatDwellSeconds(_uniformDwellMs),
              onChanged: (v) => setState(() => _uniformDwellMs = v.round()),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final ms in _dwellPresets)
                  ChoiceChip(
                    label: Text(_draftConfig.formatDwellSeconds(ms)),
                    selected: _uniformDwellMs == ms,
                    onSelected: (_) => setState(() => _uniformDwellMs = ms),
                    selectedColor: AppColors.accentSoft,
                    labelStyle: TextStyle(
                      color: _uniformDwellMs == ms
                          ? AppColors.accent
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ] else
            Column(
              children: [
                for (var i = 0; i < _pageOrder.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Text(
                          CarouselPageCatalog.emoji(_pageOrder[i]),
                          style: const TextStyle(fontSize: 18),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            CarouselPageCatalog.label(_pageOrder[i]),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          _draftConfig.formatDwellSeconds(_perPageDwellMs[i]),
                          style: const TextStyle(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                TextButton(
                  onPressed: () => setState(() {
                    _perPageDwell = false;
                    _uniformDwellMs = _perPageDwellMs.isNotEmpty
                        ? _perPageDwellMs.first
                        : CarouselDefaults.dwellMs;
                  }),
                  child: const Text('改为统一时长'),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildPageGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.92,
      ),
      itemCount: CarouselPageCatalog.all.length,
      itemBuilder: (context, index) {
        final page = CarouselPageCatalog.all[index];
        final selected = _fixedPageId == page.id;
        return _PagePickTile(
          emoji: page.emoji,
          label: page.label,
          selected: selected,
          onTap: () => setState(() => _fixedPageId = page.id),
        );
      },
    );
  }

  Widget _buildBottomBar(bool connected) {
    final canSave = connected && !_saving && (_isDirty || _loadedConfig == null);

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
              label: _saving
                  ? '正在应用…'
                  : (connected ? '应用到 Cube-X' : '请先连接设备'),
              onPressed: canSave ? _save : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({
    super.key,
    required this.index,
    required this.emoji,
    required this.label,
    required this.canRemove,
    required this.onRemove,
    this.dwellLabel,
  });

  final int index;
  final String emoji;
  final String label;
  final String? dwellLabel;
  final bool canRemove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
        leading: ReorderableDragStartListener(
          index: index,
          child: const Icon(Icons.drag_handle_rounded, color: AppColors.textMuted),
        ),
        title: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${index + 1}. $label',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        subtitle: dwellLabel != null
            ? Text('停留 $dwellLabel', style: const TextStyle(fontSize: 12))
            : null,
        trailing: canRemove
            ? IconButton(
                icon: const Icon(Icons.close_rounded, size: 20),
                color: AppColors.textMuted,
                onPressed: onRemove,
                tooltip: '移出轮播',
              )
            : null,
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.selected,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected ? AppColors.accentSoft : AppColors.cardBackground,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.divider,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? Colors.white : AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: selected ? AppColors.accent : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: selected ? AppColors.accent : AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PagePickTile extends StatelessWidget {
  const _PagePickTile({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    colors: [AppColors.accent, AppColors.accentDeep],
                  )
                : null,
            color: selected ? null : AppColors.cardBackground,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? Colors.transparent : AppColors.divider,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 24, height: 1.1)),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
