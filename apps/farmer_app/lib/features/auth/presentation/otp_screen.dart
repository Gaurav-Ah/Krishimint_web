import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/media_assets.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/cinematic_background.dart';
import '../../../core/widgets/cinematic_button.dart';
import '../../../core/widgets/glass_card.dart';

class OtpScreen extends StatefulWidget {
  final String phoneNumber;

  const OtpScreen({
    super.key,
    this.phoneNumber = '9511858750',
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen>
    with SingleTickerProviderStateMixin {
  static const int otpLength = 6;
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  int _resendCountdown = 30;
  Timer? _timer;

  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  bool get _isOtpComplete =>
      _controllers.every((controller) => controller.text.trim().isNotEmpty);

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(otpLength, (_) => TextEditingController());
    _focusNodes = List.generate(otpLength, (_) => FocusNode());

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );

    _startResendTimer();
  }

  void _startResendTimer() {
    _timer?.cancel();
    setState(() {
      _resendCountdown = 30;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown > 0) {
        setState(() {
          _resendCountdown--;
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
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
    final otp = _controllers.map((e) => e.text.trim()).join();
    if (otp.length != otpLength) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _authService.verifyOtp(
        phone: widget.phoneNumber,
        otp: otp,
      );

      if (response.data['success'] == true) {
        final accessToken = response.data['data']['access'];
        final refreshToken = response.data['data']['refresh'];
        await _authService.saveTokens(
          access: accessToken,
          refresh: refreshToken,
        );

        if (!mounted) return;

        // Route to Login Success screen
        context.go('/login-success', extra: widget.phoneNumber);
      } else {
        _shakeController.forward(from: 0);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.data['message'] ?? 'Invalid OTP entered'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } on DioException catch (e) {
      _shakeController.forward(from: 0);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.response?.data?['message']?.toString() ??
                e.response?.data?.toString() ??
                'Verification failed. Please check the code.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    } catch (e) {
      _shakeController.forward(from: 0);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.error,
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

  Future<void> _onResendPressed() async {
    if (_resendCountdown > 0) return;

    try {
      await _authService.sendOtp(phone: widget.phoneNumber);
      _startResendTimer();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('OTP resent successfully'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth > 600 ? screenWidth * 0.22 : 24.0;

    final boxSize =
        ((screenWidth - horizontalPadding * 2 - 40) - (otpLength - 1) * 10) /
            otpLength;
    final clampedBoxSize = boxSize.clamp(40.0, 52.0);

    final displayPhone = widget.phoneNumber.length >= 10
        ? '+91 ${widget.phoneNumber.substring(0, 5)} ${widget.phoneNumber.substring(5)}'
        : '+91 ${widget.phoneNumber}';

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: CinematicBackground(
        imagePath: MediaAssets.loginBackground,
        overlayGradient: LinearGradient(
          colors: [
            AppColors.darkBackground.withValues(alpha: 0.55),
            AppColors.darkBackground.withValues(alpha: 0.85),
            AppColors.darkBackground.withValues(alpha: 0.96),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 24,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Back button
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => context.go('/login'),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Verified Shield Badge
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.teal.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.teal.withValues(alpha: 0.4),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.mark_email_read_rounded,
                      color: Color(0xFF34D399),
                      size: 32,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Glass Card
                  GlassCard(
                    borderRadius: 24,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 28,
                    ),
                    backgroundColor: Colors.white.withValues(alpha: 0.94),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Verify OTP',
                          style: AppTextStyles.heading2.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Enter the 6-digit code sent to\n$displayPhone',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),

                        const SizedBox(height: 28),

                        // 6 Digit Boxes
                        AnimatedBuilder(
                          animation: _shakeAnimation,
                          builder: (context, child) {
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(otpLength, (index) {
                                final hasFocus = _focusNodes[index].hasFocus;
                                final hasValue = _controllers[index].text.isNotEmpty;

                                return Padding(
                                  padding: EdgeInsets.only(
                                    right: index == otpLength - 1 ? 0 : 8,
                                  ),
                                  child: Container(
                                    width: clampedBoxSize,
                                    height: clampedBoxSize + 10,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: hasFocus
                                            ? AppColors.primary
                                            : (hasValue
                                                ? AppColors.teal
                                                : const Color(0xFFCBD5E1)),
                                        width: hasFocus ? 2 : 1.2,
                                      ),
                                      boxShadow: hasFocus
                                          ? [
                                              BoxShadow(
                                                color: AppColors.primary
                                                    .withValues(alpha: 0.2),
                                                blurRadius: 8,
                                                offset: const Offset(0, 2),
                                              ),
                                            ]
                                          : null,
                                    ),
                                    child: Center(
                                      child: TextField(
                                        controller: _controllers[index],
                                        focusNode: _focusNodes[index],
                                        textAlign: TextAlign.center,
                                        keyboardType: TextInputType.number,
                                        maxLength: 1,
                                        inputFormatters: [
                                          FilteringTextInputFormatter.digitsOnly,
                                        ],
                                        style: AppTextStyles.heading2.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                        decoration: const InputDecoration(
                                          counterText: '',
                                          border: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                        onChanged: (value) =>
                                            _onDigitChanged(index, value),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            );
                          },
                        ),

                        const SizedBox(height: 24),

                        // Resend Countdown & Action
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_resendCountdown > 0)
                              Text(
                                'Resend OTP in 00:${_resendCountdown.toString().padLeft(2, '0')}',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              )
                            else
                              GestureDetector(
                                onTap: _onResendPressed,
                                child: Text(
                                  'Resend OTP',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Verify Button
                        CinematicButton(
                          label: 'Verify',
                          isLoading: _isLoading,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF134E35), Color(0xFF1F7A56)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          onPressed: _isOtpComplete ? _onVerifyPressed : null,
                        ),

                        const SizedBox(height: 16),

                        // Change Number Action
                        GestureDetector(
                          onTap: () => context.go('/login'),
                          child: Text(
                            'Change Number',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}