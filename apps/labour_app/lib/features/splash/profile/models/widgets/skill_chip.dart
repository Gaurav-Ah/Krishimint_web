import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/custom_textfield.dart';
import '../../../../../core/widgets/primary_button.dart';
import '../../../../../core/theme/app_radius.dart';

/// A reusable chip representing a single skill.
///
/// Supports a removable state (with a close icon) for use in
/// editable skill lists, and a static state for read-only display.
class SkillChip extends StatelessWidget {
  const SkillChip({
    super.key,
    required this.label,
    this.onRemove,
    this.selected = false,
    this.onTap,
  });

  final String label;
  final VoidCallback? onRemove;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color bgColor =
        selected ? AppColors.primary : AppColors.primary.withOpacity(0.08);
    final Color textColor = selected ? Colors.white : AppColors.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.pill,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: onRemove != null ? 12 : 14,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: AppRadius.pill,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
            if (onRemove != null) ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onRemove,
                child: Icon(Icons.close_rounded, size: 14, color: textColor),
              ),
            ],
          ],
        ),
      ),
    );
  }
}