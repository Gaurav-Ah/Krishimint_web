import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
//import 'package:google_fonts/google_fonts.dart';

class PhoneInput extends StatelessWidget {
  final TextEditingController controller;
  final String countryCode;

  //static const Color textColor = Color(0xFF1E293B);
  //static const Color primaryColor = Color(0xFF2E7D32);
  //static const Color fieldFillColor = Color(0xFFF8FAFC);

  const PhoneInput({
    super.key,
    required this.controller,
    this.countryCode = '+91',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha:0.06)),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '🇮🇳',
                  style: TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 8),
                Text(
                    countryCode,
                    style: AppTextStyles.bodyLarge,
                ),
              ],
            ),
          ),
          Container(
            height: 28,
            width: 1,
            color: Colors.black.withValues(alpha:0.1),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              style: AppTextStyles.bodyLarge,
              decoration: InputDecoration(
                counterText: '',
                hintText: 'Phone number',
                hintStyle: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.textSecondary.withValues(alpha: 0.35),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}