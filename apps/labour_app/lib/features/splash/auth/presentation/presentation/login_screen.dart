import 'package:flutter/material.dart';

import 'package:labour_app/core/theme/app_colors.dart';
import 'package:labour_app/core/theme/app_spacing.dart';
import 'package:labour_app/core/widgets/primary_button.dart';
import '../widgets/auth_header.dart';
import '../widgets/phone_input.dart';

/// Login screen where the labourer enters their phone number
/// to receive an OTP.
///
/// NOTE: This screen currently manages loading state locally.
/// Once `auth_provider.dart` is available, wire `_sendOtp` to call
/// the provider's `sendOtp` method instead of the placeholder delay.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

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
      // NOTE: Replace with actual AuthProvider/AuthService call:
      // await context.read<AuthProvider>().sendOtp(_phoneController.text);
      await Future.delayed(const Duration(milliseconds: 900));

      if (!mounted) return;
      Navigator.of(context).pushNamed(
        '/otp',
        arguments: {'phone': _phoneController.text},
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send OTP. Please try again.')),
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