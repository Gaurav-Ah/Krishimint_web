import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../../../core/widgets/primary_button.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _wageController = TextEditingController();
  final _skillsController = TextEditingController();
  final _experienceController = TextEditingController();
  bool _isAvailable = true;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _wageController.dispose();
    _skillsController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final res = await ApiClient.get(ApiConstants.labourProfile);
      final data = res['data'] as Map<String, dynamic>?;
      if (mounted && data != null) {
        _nameController.text = (data['name'] ?? '').toString();
        _wageController.text = (data['daily_wage'] ?? '').toString();
        final skills = data['skills'];
        if (skills is List) {
          _skillsController.text = skills.join(', ');
        } else if (skills is String) {
          _skillsController.text = skills;
        }
        _experienceController.text = (data['experience_years'] ?? '').toString();
        _isAvailable = data['is_available'] != false;
      }
    } catch (_) {
      // keep defaults
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final skillsList = _skillsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      await ApiClient.put(ApiConstants.labourProfile, data: {
        'name': _nameController.text.trim(),
        'daily_wage': double.tryParse(_wageController.text.trim()) ?? 500,
        'skills': skillsList,
        'experience_years': int.tryParse(_experienceController.text.trim()) ?? 1,
        'is_available': _isAvailable,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update profile: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('Edit Worker Profile', style: AppTextStyles.heading3)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomTextField(
                      controller: _nameController,
                      label: 'Full Name',
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    CustomTextField(
                      controller: _wageController,
                      label: 'Expected Daily Wage (₹)',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    CustomTextField(
                      controller: _experienceController,
                      label: 'Experience (years)',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    CustomTextField(
                      controller: _skillsController,
                      label: 'Skills (comma-separated)',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SwitchListTile(
                      value: _isAvailable,
                      onChanged: (val) => setState(() => _isAvailable = val),
                      title: const Text('Available for Work'),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    PrimaryButton(
                      label: _saving ? 'Saving...' : 'Save Profile',
                      onPressed: _saving ? null : _saveProfile,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
