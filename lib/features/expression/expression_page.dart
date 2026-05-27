import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ble/ble_constants.dart';
import '../../design/colors.dart';
import '../../design/components.dart';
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

  void _onMoodSelected(String mood) {
    setState(() => _currentMood = mood);
    ref.read(deviceRepositoryProvider).setExpression(mood);
  }

  void _triggerAnimation(String anim) {
    ref.read(deviceRepositoryProvider).triggerAnimation(anim);
  }

  void _setEyePosition(String position) {
    ref.read(deviceRepositoryProvider).setEyePosition(position);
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
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Eye preview showing current mood
            EyePreview(mood: _currentMood),
            const SizedBox(height: 24),

            // Mood section
            const SectionLabel(text: '心情'),
            const SizedBox(height: 8),
            MoodSelector(
              currentMood: _currentMood,
              onMoodSelected: _onMoodSelected,
            ),
            const SizedBox(height: 24),

            // Animation section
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

            // Eye position section
            const SectionLabel(text: '视线'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: '左看',
                    onPressed: () => _setEyePosition(EyePositions.left),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    label: '默认',
                    onPressed: () => _setEyePosition(EyePositions.dflt),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    label: '右看',
                    onPressed: () => _setEyePosition(EyePositions.right),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
