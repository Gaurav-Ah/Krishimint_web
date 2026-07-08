import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
class LanguageOption {
final String flag;
final String name;
final String description;
const LanguageOption({
required this.flag,
required this.name,
required this.description,
});
}
class LanguageScreen extends StatefulWidget {
const LanguageScreen({super.key});
@override
State<LanguageScreen> createState() => _LanguageScreenState();
}
class _LanguageScreenState extends State<LanguageScreen>
with SingleTickerProviderStateMixin {
static const Color primaryColor = Color(0xFF2E7D32);
//static const Color secondaryColor = Color(0xFFF57C00);
static const Color backgroundColor = Color(0xFFF8FAFC);
static const Color textColor = Color(0xFF1E293B);
static const List<LanguageOption> _languages = [
LanguageOption(
flag: '🇬🇧',
name: 'English',
description: 'Continue in English',
),
LanguageOption(
flag: '🇮🇳',
name: 'हिंदी',
description: 'हिंदी में जारी रखें',
),
LanguageOption(
flag: '🇮🇳',
name: 'मराठी',
description: 'मराठीत सुरू ठेवा',
),
];
int? _selectedIndex;
late final AnimationController _fadeController;
late final Animation<double> _fadeAnimation;
@override
void initState() {
super.initState();
_fadeController = AnimationController(
vsync: this,
duration: const Duration(milliseconds: 600),
);
_fadeAnimation = CurvedAnimation(
parent: _fadeController,
curve: Curves.easeOut,
);
_fadeController.forward();
}
@override
void dispose() {
_fadeController.dispose();
super.dispose();
}
void _onLanguageSelected(int index) {
setState(() {
_selectedIndex = index;
});
}
void _onContinuePressed() {
  if (_selectedIndex == null) return;

  context.go('/onboarding');
}
@override
Widget build(BuildContext context) {
final screenWidth = MediaQuery.of(context).size.width;
final horizontalPadding = screenWidth > 600 ? screenWidth * 0.15 : 24.0;
final isSelectionMade = _selectedIndex != null;
return Scaffold(
  backgroundColor: backgroundColor,
  body: SafeArea(
    child: FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    height: 96,
                    width: 96,
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Choose Your Language',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Select your preferred language to continue',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: textColor.withValues(alpha:0.6),
                    ),
                  ),
                  const SizedBox(height: 40),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _languages.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final language = _languages[index];
                      final isSelected = _selectedIndex == index;

                      return _LanguageCard(
                        language: language,
                        isSelected: isSelected,
                        primaryColor: primaryColor,
                        textColor: textColor,
                        onTap: () => _onLanguageSelected(index),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              16,
              horizontalPadding,
              24,
            ),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: isSelectionMade ? _onContinuePressed : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  disabledBackgroundColor: primaryColor.withValues(alpha:0.35),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Continue',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  ),
);
}
}
class _LanguageCard extends StatelessWidget {
final LanguageOption language;
final bool isSelected;
final Color primaryColor;
final Color textColor;
final VoidCallback onTap;
const _LanguageCard({
required this.language,
required this.isSelected,
required this.primaryColor,
required this.textColor,
required this.onTap,
});
@override
Widget build(BuildContext context) {
return GestureDetector(
onTap: onTap,
child: AnimatedContainer(
duration: const Duration(milliseconds: 250),
curve: Curves.easeOut,
padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
decoration: BoxDecoration(
color: isSelected ? primaryColor.withValues(alpha:0.08) : Colors.white,
borderRadius: BorderRadius.circular(20),
border: Border.all(
color: isSelected ? primaryColor : Colors.transparent,
width: 2,
),
boxShadow: [
BoxShadow(
color: Colors.black.withValues(
  alpha: isSelected ? 0.04 : 0.06,
),
blurRadius: 16,
offset: const Offset(0, 6),
),
],
),
child: Row(
children: [
Text(
language.flag,
style: const TextStyle(fontSize: 32),
),
const SizedBox(width: 16),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
language.name,
style: GoogleFonts.poppins(
fontSize: 18,
fontWeight: FontWeight.w600,
color: textColor,
),
),
const SizedBox(height: 4),
Text(
language.description,
style: GoogleFonts.poppins(
fontSize: 13,
fontWeight: FontWeight.w400,
color: textColor.withValues(alpha:0.55),
),
),
],
),
),
AnimatedSwitcher(
duration: const Duration(milliseconds: 200),
child: isSelected
? Container(
key: const ValueKey('selected'),
width: 26,
height: 26,
decoration: BoxDecoration(
color: primaryColor,
shape: BoxShape.circle,
),
child: const Icon(
Icons.check,
size: 16,
color: Colors.white,
),
)
: const SizedBox(
key: ValueKey('unselected'),
width: 26,
height: 26,
),
),
],
),
),
);
}
}