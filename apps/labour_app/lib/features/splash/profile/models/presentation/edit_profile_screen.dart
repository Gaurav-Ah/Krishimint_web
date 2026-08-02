import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/custom_textfield.dart';
import '../../../../../core/widgets/primary_button.dart';
import '../../../../../core/widgets/loading_widget.dart';
import '../widgets/profile_header.dart';

/// Allows the labourer to edit their name, phone, and profile photo.
///
/// NOTE: This screen currently uses local mock state. Once
/// `profile_provider.dart` is available, replace `_loadProfile` and
/// `_saveProfile` with data from `context.read<ProfileProvider>()`.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _bioController = TextEditingController();
  final _locationController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  String? _photoUrl;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);

    // NOTE: Replace with actual ProfileProvider/LabourService call:
    // final profile = await context.read<ProfileProvider>().fetchProfile();
    await Future.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;
    setState(() {
      _nameController.text = 'Ramesh Kumar';
      _phoneController.text = '+91 9876543210';
      _bioController.text = 'Experienced farm labourer specializing in harvesting.';
      _locationController.text = 'Nashik, Maharashtra';
      _photoUrl = null;
      _isLoading = false;
    });
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    // NOTE: Replace with actual ProfileProvider/LabourService call:
    // await context.read<ProfileProvider>().updateProfile(...);
    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully')),
    );
    Navigator.of(context).pop();
  }

  void _onEditPhoto() {
    // NOTE: Wire to image_picker + upload flow once storage_service.dart
    // supports photo uploads.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Photo upload coming soon')),
    );
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name is required';
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone number is required';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Edit Profile', style: AppTextStyles.heading3),
      ),
      body: _isLoading
          ? const LoadingWidget(message: 'Loading profile...')
          : SingleChildScrollView(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: ProfileHeader(
                        name: _nameController.text,
                        phone: _phoneController.text,
                        photoUrl: _photoUrl,
                        onEditPhoto: _onEditPhoto,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xl),
                    CustomTextField(
                      label: 'Full Name',
                      controller: _nameController,
                      hint: 'Enter your full name',
                      prefixIcon: Icons.person_outline_rounded,
                      validator: _validateName,
                    ),
                    SizedBox(height: AppSpacing.md),
                    CustomTextField(
                      label: 'Phone Number',
                      controller: _phoneController,
                      hint: 'Enter your phone number',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: _validatePhone,
                    ),
                    SizedBox(height: AppSpacing.md),
                    CustomTextField(
                      label: 'Location',
                      controller: _locationController,
                      hint: 'Enter your city or village',
                      prefixIcon: Icons.location_on_outlined,
                    ),
                    SizedBox(height: AppSpacing.md),

                    CustomTextField(
                      label: 'Bio',
                      controller: _bioController,
                      hint: 'Tell us about yourself',
                      maxLines: 3,
                    ),

                    SizedBox(height: AppSpacing.xl),

                    PrimaryButton(
                      label: 'Save Changes',
                      isLoading: _isSaving,
                      onPressed: _saveProfile,
                    ),

                    SizedBox(height: AppSpacing.xl),

                    
                  ],
                ),
              ),
            ),
    );
  }
}