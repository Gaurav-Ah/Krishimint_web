import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth > 600 ? screenWidth * 0.1 : 20.0;

    return RefreshIndicator(
        onRefresh: () async {
            // Implement your refresh logic here
        },
        child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 20,
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    Text('Profile', style: AppTextStyles.heading1),
                    const SizedBox(height: 20),
                    Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withValues(alpha:0.05),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                ),
                            ],
                        ),
                        child: Row(
                            children: [
                                GestureDetector(
                                    onTap: () {
                                        // TODO: Change profile picture
                                    },
                                    child: CircleAvatar(
                                        radius: 34,
                                        backgroundColor: AppColors.primary.withValues(alpha:0.1),
                                        child: Icon(
                                            Icons.person,
                                            color: AppColors.primary,
                                            size: 36,
                                        ),
                                    ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                    child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                            Text(
                                                'Anil Deshmukh',
                                                style: AppTextStyles.heading3.copyWith(
                                                fontWeight: FontWeight.w700,
                                                ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                                '+91 98765 43210',
                                                style: AppTextStyles.caption,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                                'Nashik, Maharashtra',
                                                style: AppTextStyles.caption,
                                            ),
                                        ],
                                    ),
                                ),
                                Icon(
                                    Icons.edit_rounded,
                                    color: AppColors.textPrimary.withValues(alpha:0.4),
                                    size: 20,
                                ),
                            ],
                        ),
                    ),
                    const SizedBox(height: 24),
                    Text('Account', style: AppTextStyles.heading3),
                    const SizedBox(height: 12),
                    _ProfileMenu(
                        items: const [
                            _ProfileMenuItem(
                                icon: Icons.agriculture_rounded,
                                label: 'My Farms',
                            ),
                            _ProfileMenuItem(
                                icon: Icons.payments_rounded,
                                label: 'Payment Methods',
                            ),
                            _ProfileMenuItem(
                                icon: Icons.history_rounded,
                                label: 'Job History',
                            ),
                            _ProfileMenuItem(
                                icon: Icons.language_rounded,
                                label: 'App Language',
                            ),
                        ],
                    ),
                    const SizedBox(height: 24),
                    Text('Support', style: AppTextStyles.heading3),
                    const SizedBox(height: 12),
                    _ProfileMenu(
                        items: const [
                            _ProfileMenuItem(
                                icon: Icons.help_outline_rounded,
                                label: 'Help Center',
                            ),
                            _ProfileMenuItem(
                                icon: Icons.description_outlined,
                                label: 'Terms & Conditions',
                            ),
                            _ProfileMenuItem(
                                icon: Icons.logout_rounded,
                                label: 'Logout',
                                isDestructive: true,
                            ),
                        ],
                    ),
                    const SizedBox(height: 20),
                ],
            ),
        ),
    );
  }
}

class _ProfileMenuItem {
  final IconData icon;
  final String label;
  final bool isDestructive;
  

  const _ProfileMenuItem({
    required this.icon,
    required this.label,
    this.isDestructive = false,
    
  });
}

class _ProfileMenu extends StatelessWidget {
  final List<_ProfileMenuItem> items;

  const _ProfileMenu({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isLast = index == items.length - 1;

          return Column(
            children: [
              ListTile(
                leading: Icon(
                  item.icon,
                  color: item.isDestructive
                      ? Colors.red
                      : AppColors.textPrimary.withValues(alpha:0.7),
                ),
                title: Text(
                  item.label,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: item.isDestructive ? Colors.red : AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textPrimary.withValues(alpha:0.3),
                ),
              ),
              if (!isLast)
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: Colors.black.withValues(alpha:0.06),
                ),
            ],
          );
        }),
      ),
    );
  }
}