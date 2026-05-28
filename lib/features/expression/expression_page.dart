import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ble/ble_constants.dart';
import '../../design/colors.dart';
import '../../design/components.dart';
import '../../design/decorations.dart';
import '../../design/soft_companion_widgets.dart';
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
      backgroundColor: Colors.transparent,
      body: AppMeshBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ScPageHeader(
                  title: '表情',
                  subtitle: '让它笑、让它看',
                ),
                if (!_pageReady)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warningSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.warning.withOpacity(0.3),
                      ),
                    ),
                    child: const Row(
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.warning,
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          '正在切换到表情页面…',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                EyePreview(mood: _currentMood, eyePosition: _eyePosition),
                const SizedBox(height: 20),
                AppSectionCard(
                  title: '心情',
                  child: MoodSelector(
                    currentMood: _currentMood,
                    onMoodSelected: _onMoodSelected,
                  ),
                ),
                const SizedBox(height: 12),
                AppSectionCard(
                  title: '动画',
                  child: Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: '眨眼',
                              compact: true,
                              onPressed: () =>
                                  _triggerAnimation(ExpressionAnims.blink),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: AppButton(
                              label: '困惑',
                              compact: true,
                              onPressed: () =>
                                  _triggerAnimation(ExpressionAnims.confused),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: AppButton(
                              label: '大笑',
                              compact: true,
                              onPressed: () =>
                                  _triggerAnimation(ExpressionAnims.laugh),
                            ),
                          ),
                        ],
                      ),
                ),
                const SizedBox(height: 12),
                AppSectionCard(
                  title: '视线',
                  child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 1.35,
                        ),
                        itemCount: 9,
                        itemBuilder: (context, index) {
                          final pos = _gazeGrid[index ~/ 3][index % 3];
                          final selected = pos == _eyePosition;
                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => _setEyePosition(pos),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                decoration: BoxDecoration(
                                  gradient: selected
                                      ? const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            AppColors.primary,
                                            AppColors.primaryDeep,
                                          ],
                                        )
                                      : null,
                                  color: selected
                                      ? null
                                      : AppColors.surfaceMuted,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.primary
                                        : AppColors.borderSubtle,
                                  ),
                                  boxShadow: selected
                                      ? [
                                          BoxShadow(
                                            color: AppColors.primary
                                                .withOpacity(0.22),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Center(
                                  child: Text(
                                    _gazeLabels[pos]!,
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: selected
                                          ? Colors.white
                                          : AppColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
