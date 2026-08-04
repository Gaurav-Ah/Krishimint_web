import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/custom_textfield.dart';
import '../../../../../core/widgets/primary_button.dart';

/// Reusable header showing the labourer's photo, name, phone, and
/// rating. Used at the top of profile-related screens.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.name,
    required this.phone,
    this.photoUrl,
    this.rating,
    this.onEditPhoto,
  });

  final String name;
  final String phone;
  final String? photoUrl;
  final double? rating;
  final VoidCallback? onEditPhoto;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
            CircleAvatar(
              radius: 44,
              backgroundColor: AppColors.primary.withOpacity(0.1),
              backgroundImage: photoUrl != null ? NetworkImage(photoUrl!) : null,
              child: photoUrl == null
                  ? const Icon(Icons.person, size: 44, color: AppColors.primary)
                  : null,
            ),
            if (onEditPhoto != null)
              Positioned(
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  onTap: onEditPhoto,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.surface, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt_outlined,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: AppSpacing.sm),
        Text(name, style: AppTextStyles.heading2),
        SizedBox(height: 2),
        Text(
          phone,
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        if (rating != null) ...[
          SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.star_rounded, color: AppColors.warning, size: 18),
              const SizedBox(width: 4),
              Text(
                rating!.toStringAsFixed(1),
                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(' rating', style: AppTextStyles.bodySmall),
            ],
          ),
        ],
      ],
    );
  }
}