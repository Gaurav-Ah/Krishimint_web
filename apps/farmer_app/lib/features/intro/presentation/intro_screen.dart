import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/intro_storage_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../widgets/section_indicator.dart';
import 'sections/welcome_section.dart';
import 'sections/why_krishiment_section.dart';
import 'sections/how_it_works_section.dart';
import 'sections/team_section.dart';
import 'sections/vision_section.dart';
import 'sections/contact_section.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  static const int _pageCount = 6;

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
      _onGetStarted();
    }
  }

  Future<void> _onSkip() async {
    await IntroStorageService().setIntroCompleted(true);
    if (!mounted) return;
    final token = await AuthService().getAccessToken();
    if (!mounted) return;
    if (token != null && token.isNotEmpty) {
      context.go('/dashboard');
    } else {
      context.go('/login');
    }
  }

  Future<void> _onGetStarted() async {
    await IntroStorageService().setIntroCompleted(true);
    if (!mounted) return;
    final token = await AuthService().getAccessToken();
    if (!mounted) return;
    if (token != null && token.isNotEmpty) {
      context.go('/dashboard');
    } else {
      context.go('/login');
    }
  }



  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _pageCount - 1;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: Stack(
        children: [
          // Multi-page Cinematic Flow
          PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            children: [
              const WelcomeSection(),
              const WhyKrishimentSection(),
              const HowItWorksSection(),
              const TeamSection(),
              const VisionSection(),
              ContactSection(onGetStarted: _onGetStarted),
            ],
          ),

          // Top Header Bar: Skip Button
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 8, right: 16),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 250),
                  opacity: isLastPage ? 0.0 : 1.0,
                  child: IgnorePointer(
                    ignoring: isLastPage,
                    child: TextButton(
                      onPressed: _onSkip,
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.25),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                      ),
                      child: Text(
                        'Skip',
                        style: AppTextStyles.button.copyWith(
                          fontSize: 13.5,
                          color: Colors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Bottom Floating Navigation: Indicators + Circular Next Arrow
          if (!isLastPage)
            Positioned(
              left: 24,
              right: 24,
              bottom: 24,
              child: SafeArea(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Page Indicators
                      SectionIndicator(
                        count: _pageCount,
                        currentIndex: _currentPage,
                        activeColor: const Color(0xFF14B8A6),
                        inactiveColor: Colors.white.withValues(alpha: 0.22),
                      ),

                      // Circular Next Arrow Button
                      GestureDetector(
                        onTap: _onNext,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0D9488), Color(0xFF14B8A6)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0D9488).withValues(alpha: 0.5),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
