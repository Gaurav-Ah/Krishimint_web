import 'package:flutter/material.dart';

import 'package:labour_app/core/theme/app_colors.dart';
import 'package:labour_app/core/theme/app_spacing.dart';
import 'package:labour_app/core/widgets/primary_button.dart';
import 'package:labour_app/core/services/auth_service.dart';
import '../widgets/auth_header.dart';
import '../widgets/phone_input.dart';

/// Login screen where the labourer enters their phone number
/// to receive an OTP.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _authService = AuthService();

  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    if (value.length != 10) {
      return 'Enter a valid 10-digit phone number';
    }
    return null;
  }

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _authService.sendOtp(phone: _phoneController.text.trim());

      if (!mounted) return;
      // Pass phone as a plain String — the /otp route and OtpScreen
      // constructor both expect String, not a Map.
      Navigator.of(context).pushNamed(
        '/otp',
        arguments: _phoneController.text.trim(),
      );
    } on Exception catch (e) {
      if (!mounted) return;
      final message = e.toString().contains('DioException')
          ? 'Failed to send OTP. Check your connection.'
          : 'Failed to send OTP. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: AppSpacing.xl),
                const AuthHeader(
                  title: 'Welcome, Labourer',
                  subtitle:
                      'Enter your phone number to find work and manage your jobs',
                ),
                SizedBox(height: AppSpacing.xl),
                PhoneInput(
                  controller: _phoneController,
                  validator: _validatePhone,
                  autofocus: true,
                ),
                const Spacer(),
                PrimaryButton(
                  label: 'Send OTP',
                  onPressed: _sendOtp,
                  isLoading: _isLoading,
                ),
                SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}