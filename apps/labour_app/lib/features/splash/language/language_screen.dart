import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/primary_button.dart';

/// Language selection screen shown once after Splash.
///
/// Allows the labourer to choose their preferred app language
/// before proceeding to Onboarding.
class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  // NOTE: Replace with actual supported languages / language codes
  // used by the backend or localization setup.
  final List<_LanguageOption> _languages = const [
    _LanguageOption(code: 'en', name: 'English', nativeName: 'English'),
    _LanguageOption(code: 'hi', name: 'Hindi', nativeName: 'हिंदी'),
    _LanguageOption(code: 'mr', name: 'Marathi', nativeName: 'मराठी'),
  ];

  String _selectedCode = 'en';

  void _onContinue() {
    // NOTE: Persist selected language via a language/storage provider
    // once available, then navigate to Onboarding.
    Navigator.of(context).pushReplacementNamed('/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: AppSpacing.xl),
              Text(
                'Choose Your Language',
                style: AppTextStyles.heading1,
              ),
              SizedBox(height: AppSpacing.sm),
              Text(
                'Select the language you are comfortable with',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: AppSpacing.xl),
              Expanded(
                child: ListView.separated(
                  itemCount: _languages.length,
                  separatorBuilder: (_, _) => SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final language = _languages[index];
                    final isSelected = language.code == _selectedCode;

                    return _LanguageTile(
                      language: language,
                      isSelected: isSelected,
                      onTap: () {
                        setState(() => _selectedCode = language.code);
                      },
                    );
                  },
                ),
              ),
              SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: 'Continue',
                onPressed: _onContinue,
              ),
              SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageOption {
  const _LanguageOption({
    required this.code,
    required this.name,
    required this.nativeName,
  });

  final String code;
  final String name;
  final String nativeName;
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.language,
    required this.isSelected,
    required this.onTap,
  });

  final _LanguageOption language;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.md,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.5)
              : AppColors.surface,
          borderRadius: AppRadius.md,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(language.nativeName, style: AppTextStyles.bodyLarge),
                  SizedBox(height: 2),
                  Text(
                    language.name,
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: isSelected ? AppColors.primary : AppColors.grey,
            ),
          ],
        ),
      ),
    );
  }
}