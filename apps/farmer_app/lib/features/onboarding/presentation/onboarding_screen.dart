import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
class OnboardingPageData {
final String image;
final String title;
final String subtitle;
const OnboardingPageData({
required this.image,
required this.title,
required this.subtitle,
});
}
class OnboardingScreen extends StatefulWidget {
const OnboardingScreen({super.key});
@override
State<OnboardingScreen> createState() => _OnboardingScreenState();
}
class _OnboardingScreenState extends State<OnboardingScreen> {
static const Color primaryColor = Color(0xFF2E7D32);
//static const Color secondaryColor = Color(0xFFF57C00);
static const Color backgroundColor = Colors.white;
static const Color textColor = Color(0xFF1E293B);
static const List<OnboardingPageData> _pages = [
OnboardingPageData(
image: 'assets/images/onboarding1.png',
title: 'Find Skilled Labour',
subtitle: 'Connect with verified agricultural workers nearby.',
),
OnboardingPageData(
image: 'assets/images/onboarding2.png',
title: 'Track Jobs Live',
subtitle: 'Monitor job progress and worker locations in real time.',
),
OnboardingPageData(
image: 'assets/images/onboarding3.png',
title: 'Secure Payments',
subtitle: 'Pay workers safely through the app after work completion.',
),
];
final PageController _pageController = PageController();
int _currentPage = 0;
bool get _isLastPage => _currentPage == _pages.length - 1;
@override
void dispose() {
_pageController.dispose();
super.dispose();
}
void _onSkipPressed() {
_pageController.animateToPage(
_pages.length - 1,
duration: const Duration(milliseconds: 400),
curve: Curves.easeInOut,
);
}
void _onNextPressed() {
if (_isLastPage) {
_onGetStartedPressed();
return;
}
_pageController.nextPage(
duration: const Duration(milliseconds: 400),
curve: Curves.easeInOut,
);
}
void _onGetStartedPressed() {
  context.go('/login');
}
@override
Widget build(BuildContext context) {
final screenWidth = MediaQuery.of(context).size.width;
final horizontalPadding = screenWidth > 600 ? screenWidth * 0.15 : 24.0;
return Scaffold(
  backgroundColor: backgroundColor,
  body: SafeArea(
    child: Column(
      children: [
        Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 16,
            ),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: _isLastPage ? 0 : 1,
              child: IgnorePointer(
                ignoring: _isLastPage,
                child: TextButton(
                  onPressed: _onSkipPressed,
                  child: Text(
                    'Skip',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: textColor.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              final page = _pages[index];
              return _OnboardingPage(
                data: page,
                horizontalPadding: horizontalPadding,
                textColor: textColor,
              );
            },
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _pages.length,
              (index) => _PageIndicatorDot(
                isActive: _currentPage == index,
                activeColor: primaryColor,
                inactiveColor: primaryColor.withValues(alpha:0.2),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            24,
            horizontalPadding,
            24,
          ),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _onNextPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  _isLastPage ? 'Get Started' : 'Next',
                  key: ValueKey(_isLastPage),
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  ),
);
}
}
class _OnboardingPage extends StatelessWidget {
final OnboardingPageData data;
final double horizontalPadding;
final Color textColor;
const _OnboardingPage({
required this.data,
required this.horizontalPadding,
required this.textColor,
});
@override
Widget build(BuildContext context) {
final screenHeight = MediaQuery.of(context).size.height;
return SingleChildScrollView(
  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
  child: Column(
    children: [
      SizedBox(height: screenHeight * 0.04),
      SizedBox(
        height: screenHeight * 0.38,
        child: Image.asset(
          data.image,
          fit: BoxFit.contain,
        ),
      ),
      SizedBox(height: screenHeight * 0.06),
      Text(
        data.title,
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
      const SizedBox(height: 12),
      Text(
        data.subtitle,
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: textColor.withValues(alpha:0.6),
          height: 1.5,
        ),
      ),
    ],
  ),
);
}
}
class _PageIndicatorDot extends StatelessWidget {
final bool isActive;
final Color activeColor;
final Color inactiveColor;
const _PageIndicatorDot({
required this.isActive,
required this.activeColor,
required this.inactiveColor,
});
@override
Widget build(BuildContext context) {
return AnimatedContainer(
duration: const Duration(milliseconds: 300),
curve: Curves.easeOut,
margin: const EdgeInsets.symmetric(horizontal: 4),
width: isActive ? 24 : 8,
height: 8,
decoration: BoxDecoration(
color: isActive ? activeColor : inactiveColor,
borderRadius: BorderRadius.circular(4),
),
);
}
}