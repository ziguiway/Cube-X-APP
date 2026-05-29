import 'package:flutter/material.dart';

import '../../core/ble/ble_constants.dart';
import '../../design/colors.dart';
import '../../design/decorations.dart';

/// 2×2 mood grid with tactile selection states.
class MoodSelector extends StatelessWidget {
  const MoodSelector({
    super.key,
    required this.currentMood,
    required this.onMoodSelected,
  });

  final String currentMood;
  final ValueChanged<String> onMoodSelected;

  static const List<Map<String, String>> _moods = [
    {'key': ExpressionMoods.happy, 'emoji': '😊', 'label': '开心'},
    {'key': ExpressionMoods.dflt, 'emoji': '😐', 'label': '默认'},
    {'key': ExpressionMoods.tired, 'emoji': '😴', 'label': '疲倦'},
    {'key': ExpressionMoods.angry, 'emoji': '😠', 'label': '生气'},
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 52,
      ),
      itemCount: _moods.length,
      itemBuilder: (context, index) {
        final mood = _moods[index];
        final isSelected = mood['key'] == currentMood;
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onMoodSelected(mood['key']!),
            borderRadius: BorderRadius.circular(14),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: isSelected
                  ? AppDecorations.accentGradient.copyWith(
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withOpacity(0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    )
                  : AppDecorations.card(elevated: false),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    mood['emoji']!,
                    style: const TextStyle(fontSize: 22),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    mood['label']!,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
