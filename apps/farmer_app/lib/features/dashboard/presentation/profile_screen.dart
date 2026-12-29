import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = 'Farmer';
  String _phone = '';
  String _location = 'India';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final meRes = await ApiClient.get(ApiConstants.currentUser);
      final meData = meRes['data'] as Map<String, dynamic>?;
      final profileRes = await ApiClient.get(ApiConstants.farmerProfile).catchError((_) => <String, dynamic>{});
      final profileData = profileRes['data'] as Map<String, dynamic>?;

      if (mounted) {
        setState(() {
          _name = (profileData?['name'] ?? meData?['username'] ?? 'Farmer').toString();
          _phone = (meData?['phone_number'] ?? '').toString();
          _location = (profileData?['village'] ?? profileData?['district'] ?? 'India').toString();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _editProfileDialog() async {
    final nameCtrl = TextEditingController(text: _name);
    final locCtrl = TextEditingController(text: _location);
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Edit Farmer Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
            const SizedBox(height: 10),
            TextField(controller: locCtrl, decoration: const InputDecoration(labelText: 'Village / District')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Save')),
        ],
      ),
    );
    if (saved == true) {
      try {
        await ApiClient.put(ApiConstants.farmerProfile, data: {
          'name': nameCtrl.text.trim(),
          'village': locCtrl.text.trim(),
        });
        await _loadProfile();
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not update profile right now.')),
          );
        }
      }
    }
  }

  void _showInfoDialog(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title),
        content: SingleChildScrollView(child: Text(body)),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close')),
        ],
      ),
    );
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await AuthService().logout();
      if (mounted) context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth > 600 ? screenWidth * 0.1 : 20.0;

    return RefreshIndicator(
      onRefresh: _loadProfile,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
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
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : Row(
                      children: [
                        CircleAvatar(
                          radius: 34,
                          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                          child: const Icon(Icons.person, color: AppColors.primary, size: 36),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_name, style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.w700)),
                              if (_phone.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(_phone, style: AppTextStyles.caption),
                              ],
                              const SizedBox(height: 4),
                              Text(_location, style: AppTextStyles.caption),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_rounded),
                          onPressed: _editProfileDialog,
                          tooltip: 'Edit profile',
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 24),
            Text('Account', style: AppTextStyles.heading3),
            const SizedBox(height: 12),
            _ProfileMenu(
              items: [
                _ProfileMenuItem(icon: Icons.edit_rounded, label: 'Edit Profile', onTap: _editProfileDialog),
                _ProfileMenuItem(icon: Icons.agriculture_rounded, label: 'Hire Labour & Jobs', onTap: () => context.push('/hire-labour')),
                _ProfileMenuItem(icon: Icons.account_balance_rounded, label: 'Government Schemes', onTap: () => context.push('/schemes')),
              ],
            ),
            const SizedBox(height: 24),
            Text('Support & Legal', style: AppTextStyles.heading3),
            const SizedBox(height: 12),
            _ProfileMenu(
              items: [
                _ProfileMenuItem(
                  icon: Icons.help_outline_rounded,
                  label: 'Help Center',
                  onTap: () => _showInfoDialog('Help Center', 'Need assistance with KRISHIMENT? Contact Gaurav Ahire at gauravahire098@gmail.com.'),
                ),
                _ProfileMenuItem(
                  icon: Icons.privacy_tip_outlined,
                  label: 'Privacy Policy',
                  onTap: () => _showInfoDialog('Privacy Policy', 'KRISHIMENT collects your phone number, farm profile, and job postings solely to connect farmers and agricultural workers. Maintained by Gaurav Ahire (gauravahire098@gmail.com).'),
                ),
                _ProfileMenuItem(
                  icon: Icons.description_outlined,
                  label: 'Terms & Conditions',
                  onTap: () => _showInfoDialog('Terms & Conditions', 'Crop price forecasts are statistical estimates from Agmarknet APMC data and do not guarantee mandi auction prices. Maintained by Gaurav Ahire (gauravahire098@gmail.com).'),
                ),
                _ProfileMenuItem(
                  icon: Icons.info_outline,
                  label: 'About KRISHIMENT',
                  onTap: () => _showInfoDialog('About KRISHIMENT', 'KRISHIMENT v1.0.0 — Farmer-Labour Hiring & Crop Market Intelligence Platform.\nDeveloper: Gaurav Ahire\nSupport: gauravahire098@gmail.com'),
                ),
                _ProfileMenuItem(
                  icon: Icons.logout_rounded,
                  label: 'Logout',
                  isDestructive: true,
                  onTap: _handleLogout,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenu extends StatelessWidget {
  final List<_ProfileMenuItem> items;
  const _ProfileMenu({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            items[i],
            if (i != items.length - 1) Divider(height: 1, indent: 56, endIndent: 20, color: Colors.grey.withValues(alpha: 0.15)),
          ],
        ],
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const _ProfileMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? Colors.red : AppColors.textPrimary;
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: isDestructive ? Colors.red : AppColors.primary),
      title: Text(label, style: AppTextStyles.bodyLarge.copyWith(color: color, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
    );
  }
}
