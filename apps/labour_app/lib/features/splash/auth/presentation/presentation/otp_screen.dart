import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'package:labour_app/core/theme/app_colors.dart';
import 'package:labour_app/core/theme/app_spacing.dart';
import 'package:labour_app/core/theme/app_text_styles.dart';
import 'package:labour_app/core/widgets/primary_button.dart';
import 'package:labour_app/core/services/auth_service.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_header.dart';
import '../widgets/otp_input.dart';

/// OTP verification screen shown after the labourer submits their
/// phone number on the Login screen.
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.phone});

  final String phone;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const int _resendSeconds = 30;

  final _authService = AuthService();

  String _code = '';
  bool _isVerifying = false;
  bool _hasError = false;
  int _secondsLeft = _resendSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  void _startResendTimer() {
    _secondsLeft = _resendSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft == 0) {
        timer.cancel();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    if (_code.length != 6) return;

    setState(() {
      _isVerifying = true;
      _hasError = false;
    });

    try {
      final response = await _authService.verifyOtp(
        phone: widget.phone,
        otp: _code,
      );

      // APIResponse envelope: { success, message, data: { access, refresh, user } }
      if (response.data['success'] == true) {
        final access = response.data['data']['access'] as String;
        final refresh = response.data['data']['refresh'] as String;

        await _authService.saveTokens(access: access, refresh: refresh);

        if (!mounted) return;
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/dashboard',
          (route) => false,
        );
      } else {
        // Backend returned success=false with a non-exception response.
        if (!mounted) return;
        setState(() => _hasError = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response.data['message']?.toString() ??
                  'Invalid OTP. Please try again.',
            ),
          ),
        );
      }
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _hasError = true);
      // Backend error message lives in e.response?.data['message'].
      final serverMessage =
          e.response?.data?['message']?.toString() ??
          'Invalid OTP. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(serverMessage)),
      );
    } on Exception {
      if (!mounted) return;
      setState(() => _hasError = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Something went wrong. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  Future<void> _resendOtp() async {
    try {
      await _authService.sendOtp(phone: widget.phone);
      _startResendTimer();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('OTP resent successfully')),
      );
    } on DioException catch (e) {
      if (!mounted) return;
      final serverMessage =
          e.response?.data?['message']?.toString() ??
          'Failed to resend OTP. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(serverMessage)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: AppSpacing.xl),
              AuthHeader(
                title: 'Verify OTP',
                subtitle: 'Enter the 6-digit code sent to +91 ${widget.phone}',
                icon: Icons.sms_outlined,
              ),
              SizedBox(height: AppSpacing.xl),
              OtpInput(
                hasError: _hasError,
                onChanged: (code) => setState(() => _code = code),
                onCompleted: (code) => _verifyOtp(),
              ),
              SizedBox(height: AppSpacing.lg),
              Align(
                alignment: Alignment.centerLeft,
                child: _secondsLeft > 0
                    ? Text(
                        'Resend code in 0:${_secondsLeft.toString().padLeft(2, '0')}',
                        style: AppTextStyles.bodySmall,
                      )
                    : AuthButton(
                        label: 'Resend OTP',
                        onPressed: _resendOtp,
                      ),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Verify & Continue',
                onPressed: _code.length == 6 ? _verifyOtp : null,
                isLoading: _isVerifying,
              ),
              SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}