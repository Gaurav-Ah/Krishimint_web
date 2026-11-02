import 'package:flutter/material.dart';
import '../../../../core/constants/media_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/cinematic_background.dart';

class TeamMember {
  final String name;
  final String role;
  final String contribution;
  final String imagePath;
  final String initials;
  final Color badgeColor;

  const TeamMember({
    required this.name,
    required this.role,
    required this.contribution,
    required this.imagePath,
    required this.initials,
    required this.badgeColor,
  });
}

class TeamSection extends StatefulWidget {
  const TeamSection({super.key});

  @override
  State<TeamSection> createState() => _TeamSectionState();
}

class _TeamSectionState extends State<TeamSection> {
  int? _expandedIndex;

  static const List<TeamMember> _members = [
    TeamMember(
      name: 'Sushant Kanchalwad',
      role: 'Project Lead • AI & Backend',
      contribution:
          'Building the intelligence, architectures, and backend systems behind KRISHIMENT.',
      imagePath: MediaAssets.teamSushant,
      initials: 'SK',
      badgeColor: Color(0xFF10B981),
    ),
    TeamMember(
      name: 'Ruchita Patil',
      role: 'UI/UX Design • Frontend',
      contribution:
          'Crafting intuitive, accessible mobile experiences tailored for rural farming communities.',
      imagePath: MediaAssets.teamRuchita,
      initials: 'RP',
      badgeColor: Color(0xFFF59E0B),
    ),
    TeamMember(
      name: 'Ganesh More',
      role: 'Flutter Development • Mobile App',
      contribution:
          'Developing high-performance, resilient cross-platform mobile client applications.',
      imagePath: MediaAssets.teamGanesh,
      initials: 'GM',
      badgeColor: Color(0xFF06B6D4),
    ),
    TeamMember(
      name: 'Aditya Shinde',
      role: 'Backend Development • Django & APIs',
      contribution:
          'Architecting scalable REST endpoints, security layers, and database models.',
      imagePath: MediaAssets.teamAditya,
      initials: 'AS',
      badgeColor: Color(0xFF8B5CF6),
    ),
    TeamMember(
      name: 'Pratik Jadhav',
      role: 'Database & DevOps',
      contribution:
          'Ensuring cloud infrastructure reliability, CI/CD pipelines, and high availability.',
      imagePath: MediaAssets.teamPratik,
      initials: 'PJ',
      badgeColor: Color(0xFFEC4899),
    ),
    TeamMember(
      name: 'Sneha Kulkarni',
      role: 'Research & Content',
      contribution:
          'Conducting field usability interviews, farmer community engagement, and agricultural research.',
      imagePath: MediaAssets.teamSneha,
      initials: 'SK',
      badgeColor: Color(0xFFF97316),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return CinematicBackground(
      imagePath: MediaAssets.loginBackground,
      overlayGradient: LinearGradient(
        colors: [
          AppColors.darkBackground.withValues(alpha: 0.6),
          AppColors.darkBackground.withValues(alpha: 0.9),
          AppColors.darkBackground.withValues(alpha: 0.98),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // Header
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 18,
                    decoration: BoxDecoration(
                      color: AppColors.teal,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'OUR TEAM',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.teal,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              Text(
                'Meet the Team Behind KRISHIMENT',
                style: AppTextStyles.heading1.copyWith(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                'A group of passionate thinkers, builders and problem solvers.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: const Color(0xFF94A3B8),
                ),
              ),

              const SizedBox(height: 18),

              // Responsive 2-column Grid of Confirmed Team Members
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 580;
                  final crossAxisCount = isWide ? 3 : 2;
                  final itemWidth = (constraints.maxWidth - (crossAxisCount - 1) * 12) /
                      crossAxisCount;

                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: List.generate(_members.length, (index) {
                      final member = _members[index];
                      final isSelected = _expandedIndex == index;

                      return SizedBox(
                        width: itemWidth,
                        child: _TeamCard(
                          member: member,
                          isExpanded: isSelected,
                          onTap: () {
                            setState(() {
                              _expandedIndex = isSelected ? null : index;
                            });
                          },
                        ),
                      );
                    }),
                  );
                },
              ),

              const SizedBox(height: 20),

              // Footer Quote
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Text(
                    '"Different skills. One vision. A better tomorrow for farmers."',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.quoteStyle.copyWith(
                      color: const Color(0xFFFDE68A),
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 70), // Spacing for bottom navigation bar
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamCard extends StatelessWidget {
  final TeamMember member;
  final bool isExpanded;
  final VoidCallback onTap;

  const _TeamCard({
    required this.member,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isExpanded
              ? Colors.white.withValues(alpha: 0.14)
              : Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isExpanded
                ? member.badgeColor.withValues(alpha: 0.8)
                : Colors.white.withValues(alpha: 0.12),
            width: isExpanded ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isExpanded ? 0.25 : 0.1),
              blurRadius: isExpanded ? 12 : 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Avatar Placeholder (with support for photo drop-in)
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    member.badgeColor.withValues(alpha: 0.35),
                    member.badgeColor.withValues(alpha: 0.85),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.35),
                  width: 2,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  member.imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback to elegant initials monogram
                    return Center(
                      child: Text(
                        member.initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 19,
                          letterSpacing: 1,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Name
            Text(
              member.name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyLarge.copyWith(
                color: Colors.white,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 3),

            // Role
            Text(
              member.role,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: member.badgeColor,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),

            if (isExpanded) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  member.contribution,
                  style: AppTextStyles.caption.copyWith(
                    color: const Color(0xFFE2E8F0),
                    fontSize: 10.5,
                    height: 1.35,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
