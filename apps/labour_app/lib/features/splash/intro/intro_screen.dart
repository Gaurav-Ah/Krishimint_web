import 'package:flutter/material.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/labour_intro_placeholder.dart';
import '../../../core/widgets/primary_button.dart';

/// Cinematic multi-page Intro screen for Labour App.
///
/// Features 6 slides corresponding to identifiers labour_intro_01 through labour_intro_06.
/// Implements Skip and Get Started authentication-aware navigation.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  static const int _pageCount = 6;

  final List<_IntroSlideData> _slides = const [
    _IntroSlideData(
      identifier: 'labour_intro_01',
      title: 'Welcome to Krishiment',
      subtitle: 'Connecting skilled agricultural labour with farm owners across India.',
    ),
    _IntroSlideData(
      identifier: 'labour_intro_02',
      title: 'Find Jobs Near You',
      subtitle: 'Browse daily, seasonal, and specialized farm jobs in your local area.',
    ),
    _IntroSlideData(
      identifier: 'labour_intro_03',
      title: 'Instant Application & Direct Hire',
      subtitle: 'Connect directly with farmers without middlemen or hidden commission fees.',
    ),
    _IntroSlideData(
      identifier: 'labour_intro_04',
      title: 'Fair Wages & Transparent Pay',
      subtitle: 'Know your exact daily wage upfront with secure and timely payouts.',
    ),
    _IntroSlideData(
      identifier: 'labour_intro_05',
      title: 'Verified Farmers & Safe Work',
      subtitle: 'Work with verified land owners with trust badges and transparent reviews.',
    ),
    _IntroSlideData(
      identifier: 'labour_intro_06',
      title: 'Grow Your Agricultural Career',
      subtitle: 'Build your profile, gather work ratings, and unlock high-paying farming opportunities.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_currentPage < _pageCount - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeIntro();
    }
  }

  Future<void> _completeIntro() async {
    // 1. Mark intro completed
    await StorageService.setIntroCompleted(true);
    if (!mounted) return;

    // 2. Check JWT
    final token = await StorageService.getAccessToken();
    if (!mounted) return;

    if (token != null && token.isNotEmpty) {
      Navigator.of(context).pushReplacementNamed('/dashboard');
    } else {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isLastPage = _currentPage == _pageCount - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar: Skip Button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.only(
                  right: AppSpacing.md,
                  top: AppSpacing.sm,
                ),
                child: AnimatedOpacity(
                  opacity: isLastPage ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: IgnorePointer(
                    ignoring: isLastPage,
                    child: TextButton(
                      onPressed: _completeIntro,
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        'Skip',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // PageView with 6 cinematic placeholder slides
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pageCount,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        LabourIntroPlaceholder(
                          assetIdentifier: slide.identifier,
                          height: 260,
                        ),
                        const SizedBox(height: 32),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.heading1.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            slide.subtitle,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Step Indicator Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pageCount,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: _currentPage == index ? 28 : 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? AppColors.primary
                        : AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Bottom CTA Button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: PrimaryButton(
                label: isLastPage ? 'Get Started' : 'Next',
                onPressed: _onNext,
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _IntroSlideData {
  final String identifier;
  final String title;
  final String subtitle;

  const _IntroSlideData({
    required this.identifier,
    required this.title,
    required this.subtitle,
  });
}
