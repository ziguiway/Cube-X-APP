import 'package:flutter/material.dart';

import '../../design/colors.dart';
import '../../design/decorations.dart';

class DataCard extends StatelessWidget {
  const DataCard({
    super.key,
    required this.label,
    required this.value,
    this.subtitle,
    this.valueColor,
    this.emoji,
    this.icon,
    this.iconTint,
    this.iconBackground,
  });

  final String label;
  final String value;
  final String? subtitle;
  final Color? valueColor;
  final String? emoji;
  final IconData? icon;
  final Color? iconTint;
  final Color? iconBackground;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDecorations.card(elevated: true),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (emoji != null || icon != null)
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconBackground ?? AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: emoji != null
                  ? Text(emoji!, style: const TextStyle(fontSize: 20))
                  : Icon(
                      icon,
                      size: 20,
                      color: iconTint ?? AppColors.textPrimary,
                    ),
            ),
          if (emoji != null || icon != null) const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
