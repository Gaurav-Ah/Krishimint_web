import 'package:flutter/material.dart';
//import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showLogo;

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.showLogo = true,
  });

  //static const Color textColor = Color(0xFF1E293B);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (showLogo) ...[
          Image.asset(
            'assets/images/logo.png',
            height: 88,
            width: 88,
          ),
          const SizedBox(height: 28),
        ],
        Text(
            title,
            style: AppTextStyles.heading1,
        ),
        const SizedBox(height: 8),
        Text(
            subtitle,
            style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
            ),
        ),
      ],
    );
  }
}