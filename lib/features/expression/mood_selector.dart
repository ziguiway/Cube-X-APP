import 'package:flutter/material.dart';

import '../../design/colors.dart';

/// A 4-card grid (2x2) for mood selection.
/// Each card shows an emoji + label.
/// Highlights current mood with AppColors.accent background.
class MoodSelector extends StatelessWidget {
  const MoodSelector({
    super.key,
    required this.currentMood,
    required this.onMoodSelected,
  });

  final String currentMood;
  final ValueChanged<String> onMoodSelected;

  static const List<Map<String, String>> _moods = [
    {'key': 'happy', 'emoji': '😊', 'label': '开心'},
    {'key': 'default', 'emoji': '😐', 'label': '默认'},
    {'key': 'tired', 'emoji': '😴', 'label': '疲倦'},
    {'key': 'angry', 'emoji': '😠', 'label': '生气'},
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 2.2,
      ),
      itemCount: _moods.length,
      itemBuilder: (context, index) {
        final mood = _moods[index];
        final isSelected = mood['key'] == currentMood;
        return GestureDetector(
          onTap: () => onMoodSelected(mood['key']!),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? AppColors.accent : AppColors.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.accent : AppColors.divider,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  mood['emoji']!,
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 8),
                Text(
                  mood['label']!,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
