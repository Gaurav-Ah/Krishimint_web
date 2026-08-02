import 'package:flutter/material.dart';

import 'package:labour_app/core/theme/app_colors.dart';
import 'package:labour_app/core/theme/app_spacing.dart';
import 'package:labour_app/core/theme/app_text_styles.dart';
import 'package:labour_app/core/widgets/primary_button.dart';

/// A reusable secondary text-style button used within auth screens
/// for actions like "Resend OTP" or "Change Phone Number".
///
/// For the main call-to-action (e.g. "Send OTP", "Verify"), use
/// [PrimaryButton] from core/widgets instead.
class AuthButton extends StatelessWidget {
  const AuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.trailingText,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool enabled;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: enabled ? onPressed : null,
      style: TextButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: RichText(
        text: TextSpan(
          text: label,
          style: AppTextStyles.bodyMedium.copyWith(
            color: enabled ? AppColors.primary : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
          children: trailingText != null
              ? [
                  TextSpan(
                    text: ' $trailingText',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ]
              : null,
        ),
      ),
    );
  }
}