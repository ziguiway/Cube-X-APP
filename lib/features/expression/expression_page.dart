import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ble/ble_constants.dart';
import '../../design/colors.dart';
import '../../design/components.dart';
import '../../domain/models/ble_response.dart';
import '../../providers.dart';
import 'eye_preview.dart';
import 'mood_selector.dart';

class ExpressionPage extends ConsumerStatefulWidget {
  const ExpressionPage({super.key});

  @override
  ConsumerState<ExpressionPage> createState() => _ExpressionPageState();
}

class _ExpressionPageState extends ConsumerState<ExpressionPage> {
  String _currentMood = ExpressionMoods.dflt;
  String _eyePosition = EyePositions.dflt;
  bool _pageReady = false;

  static const _gazeGrid = [
    [EyePositions.nw, EyePositions.n, EyePositions.ne],
    [EyePositions.w, EyePositions.dflt, EyePositions.e],
    [EyePositions.sw, EyePositions.s, EyePositions.se],
  ];

  static const _gazeLabels = {
    EyePositions.nw: '↖',
    EyePositions.n: '↑',
    EyePositions.ne: '↗',
    EyePositions.w: '←',
    EyePositions.dflt: '·',
    EyePositions.e: '→',
    EyePositions.sw: '↙',
    EyePositions.s: '↓',
    EyePositions.se: '↘',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _enterExpressionPage());
  }

  Future<void> _enterExpressionPage() async {
    final repo = ref.read(deviceRepositoryProvider);
    final res = await repo.switchPage(PageIds.expression);
    if (!mounted) return;
    if (res is BleFail) {
      _showBleFeedback(res);
      return;
    }
    setState(() => _pageReady = true);
  }

  void _showBleFeedback(BleResponse res) {
    final msg = switch (res) {
      BleOk() => '已发送到设备',
      BleFail(:final reason) => '失败: $reason',
      BleData(:final payload) => '数据: $payload',
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _runBle(Future<BleResponse> future) async {
    final res = await future;
    if (mounted) _showBleFeedback(res);
  }

  void _onMoodSelected(String mood) {
    setState(() => _currentMood = mood);
    _runBle(ref.read(deviceRepositoryProvider).setExpression(mood));
  }

  void _triggerAnimation(String anim) {
    _runBle(ref.read(deviceRepositoryProvider).triggerAnimation(anim));
  }

  void _setEyePosition(String position) {
    setState(() => _eyePosition = position);
    _runBle(ref.read(deviceRepositoryProvider).setEyePosition(position));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('表情'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!_pageReady)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  '正在切换到表情页面…',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            EyePreview(mood: _currentMood, eyePosition: _eyePosition),
            const SizedBox(height: 24),
            const SectionLabel(text: '心情'),
            const SizedBox(height: 8),
            MoodSelector(
              currentMood: _currentMood,
              onMoodSelected: _onMoodSelected,
            ),
            const SizedBox(height: 24),
            const SectionLabel(text: '动画'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: '眨眼',
                    onPressed: () => _triggerAnimation(ExpressionAnims.blink),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    label: '困惑',
                    onPressed: () =>
                        _triggerAnimation(ExpressionAnims.confused),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    label: '大笑',
                    onPressed: () => _triggerAnimation(ExpressionAnims.laugh),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const SectionLabel(text: '视线'),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.4,
              ),
              itemCount: 9,
              itemBuilder: (context, index) {
                final pos = _gazeGrid[index ~/ 3][index % 3];
                final selected = pos == _eyePosition;
                return Material(
                  color: selected ? AppColors.accent : AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => _setEyePosition(pos),
                    child: Center(
                      child: Text(
                        _gazeLabels[pos]!,
                        style: TextStyle(
                          fontSize: 20,
                          color:
                              selected ? Colors.white : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
