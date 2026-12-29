import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/loading_widget.dart';

/// Profile tab shown in the Dashboard's bottom navigation.
///
/// Displays profile photo, name, phone, skills, experience, daily
/// wage, availability, ratings, and a logout action.
///
/// NOTE: This screen currently uses local mock state. Once
/// `profile_provider.dart` is available, replace `_loadProfile` with
/// data from `context.watch<ProfileProvider>()`, and wire `_onLogout`
/// to the auth provider's logout method.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;

  String _name = '';
  String _phone = '';
  String? _photoUrl;
  double _rating = 0;
  double _dailyWage = 0;
  bool _isAvailable = true;
  List<String> _skills = [];
  String _experience = '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);

    try {
      final meRes = await ApiClient.get(ApiConstants.me).catchError((_) => <String, dynamic>{});
      final meData = meRes['data'] as Map<String, dynamic>?;
      final profileRes = await ApiClient.get(ApiConstants.labourProfile).catchError((_) => <String, dynamic>{});
      final p = profileRes['data'] as Map<String, dynamic>?;

      if (!mounted) return;
      setState(() {
        _name = (p?['name'] ?? meData?['username'] ?? 'Worker').toString();
        _phone = (meData?['phone_number'] ?? '').toString();
        _photoUrl = p?['profile_image']?.toString();
        _rating = (p?['rating'] as num?)?.toDouble() ?? 0.0;
        _dailyWage = (p?['daily_wage'] as num?)?.toDouble() ?? 0.0;
        _isAvailable = p?['is_available'] != false;
        final rawSkills = p?['skills'];
        _skills = rawSkills is List
            ? rawSkills.map((e) => e.toString()).toList()
            : <String>[];
        final exp = p?['experience_years'];
        _experience = exp != null ? '$exp years' : '—';
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _navigateTo(String route) {
    Navigator.of(context).pushNamed(route);
  }

  Future<void> _onLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.lg),
        title: Text('Logout', style: AppTextStyles.heading3),
        content: Text(
          'Are you sure you want to logout?',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel', style: AppTextStyles.bodyMedium),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Logout',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await AuthService().logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Profile', style: AppTextStyles.heading3),
        actions: [
          IconButton(
            onPressed: () => _navigateTo('/edit-profile'),
            icon: const Icon(Icons.edit_outlined, color: AppColors.textPrimary),
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingWidget(message: 'Loading profile...')
          : RefreshIndicator(
              onRefresh: _loadProfile,
              color: AppColors.primary,
              child: ListView(
                padding: EdgeInsets.all(AppSpacing.lg),
                children: [
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          backgroundImage:
                              _photoUrl != null ? NetworkImage(_photoUrl!) : null,
                          child: _photoUrl == null
                              ? const Icon(Icons.person, size: 44, color: AppColors.primary)
                              : null,
                        ),
                        SizedBox(height: AppSpacing.sm),
                        Text(_name, style: AppTextStyles.heading2),
                        SizedBox(height: 2),
                        Text(
                          _phone,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.star_rounded, color: AppColors.warning, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              _rating.toStringAsFixed(1),
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(' rating', style: AppTextStyles.bodySmall),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),

                  // Availability toggle
                  Container(
                    padding: EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.lg,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _isAvailable ? Icons.check_circle_rounded : Icons.pause_circle_rounded,
                          color: _isAvailable ? AppColors.success : AppColors.textSecondary,
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            _isAvailable ? 'Available for Work' : 'Not Available',
                            style: AppTextStyles.bodyLarge,
                          ),
                        ),
                        Switch(
                          value: _isAvailable,
                          activeColor: AppColors.primary,
                          onChanged: (value) {
                            setState(() => _isAvailable = value);
                            // NOTE: Persist via ProfileProvider/AvailabilityScreen flow
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),

                  // Stats row
                  Row(
                    children: [
                      Expanded(
                        child: _ProfileStatTile(
                          label: 'Daily Wage',
                          value: '₹${_dailyWage.toStringAsFixed(0)}',
                        ),
                      ),
                      SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _ProfileStatTile(
                          label: 'Experience',
                          value: _experience,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.lg),

                  // Skills
                  Text('Skills', style: AppTextStyles.heading3),
                  SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: _skills.map((skill) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.08),
                          borderRadius: AppRadius.pill,
                        ),
                        child: Text(
                          skill,
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary),
                        ),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: AppSpacing.lg),

                  // Menu items
                  _ProfileMenuTile(
                    icon: Icons.person_outline_rounded,
                    label: 'Edit Profile',
                    onTap: () => _navigateTo('/edit-profile'),
                  ),
                  _ProfileMenuTile(
                    icon: Icons.workspace_premium_outlined,
                    label: 'Skills & Expertise',
                    onTap: () => _navigateTo('/skills'),
                  ),
                  _ProfileMenuTile(
                    icon: Icons.badge_outlined,
                    label: 'Experience',
                    onTap: () => _navigateTo('/experience'),
                  ),
                  _ProfileMenuTile(
                    icon: Icons.event_available_outlined,
                    label: 'Availability',
                    onTap: () => _navigateTo('/availability'),
                  ),
                  _ProfileMenuTile(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Earnings & Payments',
                    onTap: () => _navigateTo('/earnings'),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  _ProfileMenuTile(
                    icon: Icons.logout_rounded,
                    label: 'Logout',
                    onTap: _onLogout,
                    color: AppColors.error,
                  ),
                  SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
    );
  }
}

class _ProfileStatTile extends StatelessWidget {
  const _ProfileStatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: AppTextStyles.heading3),
          SizedBox(height: 2),
          Text(label, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color tileColor = color ?? AppColors.textPrimary;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.md,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Icon(icon, size: 20, color: tileColor),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyLarge.copyWith(color: tileColor),
              ),
            ),
            if (color == null)
              const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}