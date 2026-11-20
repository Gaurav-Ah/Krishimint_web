import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../services/voice_form_service.dart';

class VoiceFillDialog extends StatefulWidget {
  final String? initialText;

  const VoiceFillDialog({super.key, this.initialText});

  static Future<Map<String, dynamic>?> show(BuildContext context) {
    return showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const VoiceFillDialog(),
    );
  }

  @override
  State<VoiceFillDialog> createState() => _VoiceFillDialogState();
}

class _VoiceFillDialogState extends State<VoiceFillDialog>
    with SingleTickerProviderStateMixin {
  final SpeechToText _speech = SpeechToText();
  final VoiceFormService _voiceService = VoiceFormService();
  late final TextEditingController _transcriptController;

  bool _isSpeechInitialized = false;
  bool _isListening = false;
  bool _isProcessingN8n = false;
  String? _errorMessage;
  String _selectedLocale = 'en_IN';
  final CancelToken _cancelToken = CancelToken();

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  final List<Map<String, String>> _locales = const [
    {'code': 'en_IN', 'name': 'English'},
    {'code': 'mr_IN', 'name': 'मराठी'},
    {'code': 'hi_IN', 'name': 'हिंदी'},
  ];

  @override
  void initState() {
    super.initState();
    _transcriptController = TextEditingController(
      text: widget.initialText ?? '',
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _initSpeech();
  }

  Future<void> _initSpeech() async {
    try {
      final available = await _speech.initialize(
        onError: (err) {
          debugPrint('SpeechToText error: ${err.errorMsg}');
          if (mounted) {
            setState(() {
              _isListening = false;
              if (err.permanent) {
                _errorMessage =
                    'Microphone permission or speech service unavailable.';
              }
            });
          }
        },
        onStatus: (status) {
          debugPrint('SpeechToText status: $status');
          if (mounted) {
            setState(() {
              _isListening = status == 'listening';
            });
          }
        },
      );

      if (mounted) {
        setState(() {
          _isSpeechInitialized = available;
          if (!available) {
            _errorMessage =
                'Voice recognition not supported in this browser/device. You can type or paste below.';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSpeechInitialized = false;
          _errorMessage =
              'Could not access speech service. You can type or paste below.';
        });
      }
    }
  }

  Future<void> _toggleListening() async {
    if (_isProcessingN8n) return;
    if (_isListening) {
      await _speech.stop();
      if (!mounted) return;
      setState(() => _isListening = false);
      return;
    }

    if (!_isSpeechInitialized) {
      await _initSpeech();
      if (!mounted) return;
      if (!_isSpeechInitialized) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Speech input unavailable. Please type your requirements below.',
            ),
          ),
        );
        return;
      }
    }

    setState(() {
      _errorMessage = null;
      _isListening = true;
    });

    try {
      await _speech.listen(
        localeId: _selectedLocale,
        onResult: (result) {
          if (mounted) {
            setState(() {
              _transcriptController.text = result.recognizedWords;
            });
          }
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 5),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _isListening = false;
          _errorMessage = 'Listening error: $e';
        });
      }
    }
  }

  Future<void> _sendToN8n() async {
    if (_isProcessingN8n) return;
    final text = _transcriptController.text.trim();
    if (text.isEmpty) {
      setState(() {
        _errorMessage = 'Please speak or enter your job requirements first.';
      });
      return;
    }

    setState(() {
      _isProcessingN8n = true;
      _errorMessage = null;
    });

    try {
      if (_isListening) {
        await _speech.stop();
        if (!mounted) return;
        setState(() => _isListening = false);
      }
      final result = await _voiceService.parseVoiceInput(
        text,
        locale: _selectedLocale,
        cancelToken: _cancelToken,
      );
      if (!mounted) return;

      if (result.isEmpty) {
        setState(() {
          _isProcessingN8n = false;
          _errorMessage =
              'Workflow completed but returned no structured data. Check your n8n workflow output format.';
        });
        return;
      }

      Navigator.of(context).pop(result);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessingN8n = false;
        _errorMessage = e is DioException
            ? 'The voice service could not be reached. Your text is preserved. Please try again.'
            : 'Could not process your voice details. Please check the service configuration or edit your text.';
      });
    }
  }

  @override
  void dispose() {
    _cancelToken.cancel('Voice dialog closed');
    _speech.stop();
    _pulseController.dispose();
    _transcriptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + keyboardPadding),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 20,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Drag Handle
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Header Row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.mic_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Fill with Voice (n8n AI)',
                        style: AppTextStyles.heading2.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Speak your job needs to auto-fill the whole form',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: Color(0xFF64748B),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Language Selector Chips
            Row(
              children: [
                const Text(
                  'Language: ',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _locales.map((loc) {
                        final isSel = _selectedLocale == loc['code'];
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(loc['name']!),
                            selected: isSel,
                            selectedColor: AppColors.primary.withValues(
                              alpha: 0.18,
                            ),
                            backgroundColor: const Color(0xFFF1F5F9),
                            labelStyle: TextStyle(
                              color: isSel
                                  ? AppColors.primaryDark
                                  : const Color(0xFF475569),
                              fontWeight: isSel
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              fontSize: 12,
                            ),
                            side: BorderSide(
                              color: isSel
                                  ? AppColors.primary
                                  : const Color(0xFFE2E8F0),
                            ),
                            onSelected: _isProcessingN8n || _isListening
                                ? null
                                : (val) {
                                    if (val) {
                                      setState(
                                        () => _selectedLocale = loc['code']!,
                                      );
                                    }
                                  },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Big Animated Microphone Button
            Center(
              child: GestureDetector(
                onTap: _isProcessingN8n ? null : _toggleListening,
                child: AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _isListening ? _pulseAnimation.value : 1.0,
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: _isListening
                                ? [
                                    const Color(0xFFDC2626),
                                    const Color(0xFFEF4444),
                                  ]
                                : [AppColors.primary, AppColors.primaryDark],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  (_isListening
                                          ? Colors.red
                                          : AppColors.primary)
                                      .withValues(alpha: 0.35),
                              blurRadius: _isListening ? 18 : 10,
                              spreadRadius: _isListening ? 4 : 1,
                            ),
                          ],
                        ),
                        child: Icon(
                          _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                _isListening
                    ? 'Listening... Tap to stop'
                    : 'Tap microphone and speak your job details',
                style: TextStyle(
                  color: _isListening
                      ? const Color(0xFFDC2626)
                      : const Color(0xFF475569),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Live Transcript Input Card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _isListening
                      ? AppColors.primary
                      : const Color(0xFFE2E8F0),
                  width: _isListening ? 1.5 : 1.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Voice Transcript / Details',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      if (_transcriptController.text.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _transcriptController.clear();
                            });
                          },
                          child: const Text(
                            'Clear',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFFDC2626),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _transcriptController,
                    maxLines: 4,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF0F172A),
                      height: 1.4,
                    ),
                    decoration: const InputDecoration(
                      hintText:
                          'e.g. "I need 6 grape harvesters in Niphad for 3 days starting tomorrow. Offering ₹550 per day with lunch."',
                      hintStyle: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF94A3B8),
                        height: 1.4,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: Color(0xFFDC2626),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                          color: Color(0xFFB91C1C),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 18),

            // Submit to n8n button
            ElevatedButton(
              onPressed: _isProcessingN8n ? null : _sendToN8n,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: _isProcessingN8n
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Analyzing with n8n AI...',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.auto_awesome_rounded, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Auto-Fill Form with n8n',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
