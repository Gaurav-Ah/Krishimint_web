import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
//import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/auth_service.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_button.dart';
import 'package:dio/dio.dart';


class OtpScreen extends StatefulWidget {
  final String phoneNumber;

  const OtpScreen({
    super.key,
    this.phoneNumber = '+91 98765 43210',
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen>
    with SingleTickerProviderStateMixin {
  //static const Color primaryColor = Color(0xFF2E7D32);
  //static const Color secondaryColor = Color(0xFFF57C00);
  //static const Color textColor = Color(0xFF1E293B);
  static const int otpLength = 6;
  final AuthService _authService = AuthService();

  bool _isLoading = false;

  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  bool get _isOtpComplete =>
      _controllers.every((controller) => controller.text.isNotEmpty);

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(otpLength, (_) => TextEditingController());
    _focusNodes = List.generate(otpLength, (_) => FocusNode());
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    _shakeController.dispose();
    super.dispose();
  }

  void _onDigitChanged(int index, String value) {
    if (value.isNotEmpty && index < otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    }
    if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    setState(() {});
  }

  Future<void> _onVerifyPressed() async {
  final otp = _controllers.map((e) => e.text).join();

  setState(() {
    _isLoading = true;
  });

  try {
    final response = await _authService.verifyOtp(
      phone: widget.phoneNumber,
      otp: otp,
    );

    if (response.data["success"] == true) {
      final accessToken = response.data["data"]["access"];
      final refreshToken = response.data["data"]["refresh"];
      await _authService.saveTokens(
        access: accessToken,
        refresh: refreshToken,
      );
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("OTP Verified Successfully"),
        ),
      );

      context.go('/dashboard');
    }
  } on DioException catch (e) {
    print(e.response?.data);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(e.response?.data.toString() ?? "Unknown Error"),
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }
}

  void _onResendPressed() {}

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth > 600 ? screenWidth * 0.15 : 24.0;
    final boxSize = ((screenWidth - horizontalPadding * 2) - (otpLength - 1) * 12) /
        otpLength;
    final clampedBoxSize = boxSize.clamp(42.0, 56.0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                color: AppColors.textPrimary,
                alignment: Alignment.centerLeft,
              ),
              const SizedBox(height: 24),
              AuthHeader(
                title: 'Verify Your Number',
                subtitle: 'Enter the 6-digit code sent to\n${widget.phoneNumber}',
                showLogo: false,
              ),
              const SizedBox(height: 40),
              AnimatedBuilder(
                animation: _shakeAnimation,
                builder: (context, child) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(otpLength, (index) {
                      return Padding(
                        padding: EdgeInsets.only(
                          right: index == otpLength - 1 ? 0 : 12,
                        ),
                        child: _OtpDigitBox(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          size: clampedBoxSize,
                          onChanged: (value) => _onDigitChanged(index, value),
                        ),
                      );
                    }),
                  );
                },
              ),
              const SizedBox(height: 32),
              Center(
                child: TextButton(
                  onPressed: _onResendPressed,
                  child: RichText(

                    text: TextSpan(
                      style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                      children: [
                        const TextSpan(text: "Didn't receive the code? "),
                        TextSpan(
                          text: 'Resend OTP',
                          style: TextStyle(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _isLoading
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : AuthButton(
                  label: 'Verify',
                  onPressed: _isOtpComplete ? _onVerifyPressed : null,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OtpDigitBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final double size;
  final ValueChanged<String> onChanged;

  //static const Color primaryColor = Color(0xFF2E7D32);
  //static const Color textColor = Color(0xFF1E293B);
  //static const Color fieldFillColor = Color(0xFFF8FAFC);

  const _OtpDigitBox({
    required this.controller,
    required this.focusNode,
    required this.size,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size,
      height: size + 8,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: focusNode.hasFocus
              ? AppColors.primary
              : Colors.black.withValues(alpha:0.08),
          width: focusNode.hasFocus ? 2 : 1,
        ),
      ),
      child: Center(
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          maxLength: 1,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: AppTextStyles.heading2.copyWith(
            color: AppColors.textPrimary,
          ),
          decoration: const InputDecoration(
            counterText: '',
            border: InputBorder.none,
          ),
          onChanged: onChanged,
        ),
      ),
    );
  }
}