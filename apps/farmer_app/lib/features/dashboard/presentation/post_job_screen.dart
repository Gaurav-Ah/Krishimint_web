import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/cinematic_button.dart';
import '../models/job_model.dart';
import '../models/post_job_form_state.dart';
import '../services/job_service.dart';
import '../../../core/services/location_service.dart';
import '../widgets/voice_fill_dialog.dart';
import '../services/voice_form_service.dart';
class PostJobScreen extends StatefulWidget {
  final JobModel? job;
  final PostJobFormState? initialFormState;
  final VoidCallback? onJobSubmitted;

  const PostJobScreen({
    super.key,
    this.job,
    this.initialFormState,
    this.onJobSubmitted,
  });

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen>
    with TickerProviderStateMixin {
  late final PageController _pageController;
  final JobService _jobService = JobService();

  late PostJobFormState _formState;

  int _currentPage = 0;
  static const int _totalSteps = 7; // 6 progressive steps + 1 review step

  bool _isSubmitting = false;
  bool _isSuccess = false;
  String? _errorMessage;

  // Controllers for text inputs
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;

  // Animation controller for successful checkmark animation
  late final AnimationController _successAnimController;
  late final Animation<double> _checkScaleAnimation;
  late final Animation<double> _checkFadeAnimation;



  final List<String> _categories = const [
    'Harvesting',
    'Sowing',
    'Spraying',
    'Weeding',
    'Irrigation',
    'Pruning',
    'Tractor Driving',
    'General Work',
  ];

  final Map<String, IconData> _categoryIcons = const {
    'Harvesting': Icons.agriculture_rounded,
    'Sowing': Icons.grain_rounded,
    'Spraying': Icons.sanitizer_rounded,
    'Weeding': Icons.grass_rounded,
    'Irrigation': Icons.water_drop_rounded,
    'Pruning': Icons.content_cut_rounded,
    'Tractor Driving': Icons.fire_truck_rounded,
    'General Work': Icons.handyman_rounded,
  };

  final List<String> _stepTitles = const [
    'What work do you need?',
    'Tell workers about the work',
    'Where is the work?',
    'When is the work?',
    'How many workers?',
    'What are you offering?',
    'Review your job',
  ];

  final List<String> _stepSubtitles = const [
    'Tell workers what kind of help you need.',
    'A clear description helps workers understand the job.',
    'Choose where workers should arrive.',
    'Choose when you need the workers.',
    'Choose the number of workers required.',
    'Set the payment for this job.',
    'Everything looks good?',
  ];

  // Presets
  final List<String> _quickLocations = const [
    'Nashik, Maharashtra',
    'Dindori, Maharashtra',
    'Niphad, Maharashtra',
    'Sinnar, Maharashtra',
    'Yeola, Maharashtra',
    'Pimpalgaon, Maharashtra',
  ];

  static const Map<String, LatLng> _quickLocationCoords = {
    'Nashik, Maharashtra': LatLng(19.9975, 73.7898),
    'Dindori, Maharashtra': LatLng(20.2030, 73.8320),
    'Niphad, Maharashtra': LatLng(20.0825, 74.1105),
    'Sinnar, Maharashtra': LatLng(19.8450, 74.0000),
    'Yeola, Maharashtra': LatLng(20.0400, 74.4850),
    'Pimpalgaon, Maharashtra': LatLng(20.1700, 73.9850),
  };

  final List<int> _wagePresets = const [400, 450, 500, 600, 750, 900];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    if (widget.job != null) {
      _formState = PostJobFormState.fromJobModel(widget.job!);
    } else if (widget.initialFormState != null) {
      _formState = widget.initialFormState!;
    } else {
      _formState = PostJobFormState();
    }

    _titleController = TextEditingController(text: _formState.title);
    _descriptionController = TextEditingController(text: _formState.description);
    _locationController = TextEditingController(text: _formState.location);



    _successAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _checkScaleAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _successAnimController,
        curve: Curves.elasticOut,
      ),
    );
    _checkFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _successAnimController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();

    _successAnimController.dispose();
    super.dispose();
  }

  void _syncState() {
    _formState.title = _titleController.text.trim();
    _formState.description = _descriptionController.text.trim();
    _formState.location = _locationController.text.trim();
  }

  void _goToStep(int step) {
    if (step < 0 || step >= _totalSteps) return;
    _syncState();
    FocusScope.of(context).unfocus();
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  bool _validateStep(int step) {
    _syncState();
    switch (step) {
      case 0:
        if (_formState.title.isEmpty) {
          _showBanner('Please provide a title for the work');
          return false;
        }
        return true;
      case 1:
        if (_formState.description.isEmpty) {
          _showBanner('Please give a brief description of the work');
          return false;
        }
        return true;
      case 2:
        if (_formState.location.isEmpty) {
          _showBanner('Please enter the farm location or choose a suggestion');
          return false;
        }
        return true;
      case 3:
        if (_formState.endDate.isBefore(_formState.startDate)) {
          _showBanner('End date cannot be before start date');
          return false;
        }
        return true;
      case 4:
        if (_formState.workersRequired <= 0) {
          _showBanner('At least 1 worker is required');
          return false;
        }
        return true;
      case 5:
        if (_formState.salary <= 0) {
          _showBanner('Please specify a fair daily payment amount');
          return false;
        }
        return true;
      default:
        return true;
    }
  }

  void _showBanner(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1E293B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _openVoiceFillDialog() async {
    final result = await VoiceFillDialog.show(context);
    if (result != null && mounted) {
      final applied = VoiceFormService.applyExtractedData(
        data: result,
        formState: _formState,
        onControllersUpdated: (title, desc, loc) {
          _titleController.text = title;
          _descriptionController.text = desc;
          _locationController.text = loc;
        },
      );

      if (applied) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Form auto-filled by Voice AI! Review details across steps.',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF0F5132),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    }
  }

  Widget _buildVoiceAssistantBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFA7F3D0)),
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _openVoiceFillDialog,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.mic_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Fill with Voice',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF065F46),
                              fontSize: 14.5,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD1FAE5),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'n8n AI',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF047857),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Speak in Marathi, Hindi or English to auto-fill',
                        style: TextStyle(
                          color: Color(0xFF047857),
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.mic_rounded, color: Colors.white, size: 14),
                      SizedBox(width: 4),
                      Text(
                        'Speak',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  }

  Future<void> _submitJob() async {
    _syncState();
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final payload = _formState.toBackendPayload();

    try {
      if (widget.job == null) {
        await _jobService.createJob(payload);
      } else {
        await _jobService.updateJob(widget.job!.id, payload);
      }

      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _isSuccess = true;
      });
      _successAnimController.forward();

      // Wait 1.4s for the premium checkmark animation before exiting
      await Future.delayed(const Duration(milliseconds: 1400));
      if (!mounted) return;

      if (widget.onJobSubmitted != null) {
        widget.onJobSubmitted!();
      }

      if (Navigator.canPop(context)) {
        Navigator.pop(context, true);
      } else {
        // Reset form for next entry when in bottom navigation tab
        setState(() {
          _currentPage = 0;
          _formState = PostJobFormState();
          _titleController.clear();
          _descriptionController.clear();
          _locationController.text = _formState.location;
          _isSuccess = false;
        });
        if (_pageController.hasClients) {
          _pageController.jumpToPage(0);
        }
      }
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = e.response?.data?['message']?.toString() ??
            e.response?.data?.toString() ??
            'Could not post job. Please check your connection and try again.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.job != null;

    if (_isSuccess) {
      return _buildSuccessScreen(isEdit);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: _buildHeader(isEdit),
      body: SafeArea(
        child: Column(
          children: [
            // Uber-style Progress Header with Animated Step & Line
            _buildAnimatedProgressHeader(),

            // Page View with smooth slide transitions
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                children: [
                  _buildStep1WorkType(),
                  _buildStep2Description(),
                  _buildStep3Location(),
                  _buildStep4Dates(),
                  _buildStep5Workers(),
                  _buildStep6Payment(),
                  _buildStep7Review(),
                ],
              ),
            ),

            if (_errorMessage != null) _buildErrorCard(),

            // Uber-style Bottom Action Bar with Smooth Buttons
            _buildBottomBar(isEdit),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildHeader(bool isEdit) {
    final canPop = Navigator.canPop(context);
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      foregroundColor: AppColors.textPrimary,
      leading: canPop
          ? IconButton(
              icon: const Icon(Icons.close_rounded, size: 24),
              onPressed: () => Navigator.pop(context),
            )
          : null,
      centerTitle: true,
      title: Text(
        isEdit ? 'Edit Farm Job' : 'Post a Farm Job',
        style: AppTextStyles.heading2.copyWith(
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      actions: [
        IconButton(
          tooltip: 'Fill with Voice',
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFA7F3D0)),
            ),
            child: const Icon(Icons.mic_rounded, size: 18, color: AppColors.primary),
          ),
          onPressed: _openVoiceFillDialog,
        ),
        if (_currentPage < _totalSteps - 1)
          TextButton(
            onPressed: () {
              if (_validateStep(_currentPage)) {
                _goToStep(_totalSteps - 1); // Skip straight to Review
              }
            },
            child: Text(
              'Review',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAnimatedProgressHeader() {
    final progress = (_currentPage + 1) / _totalSteps;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Animated step count e.g. 01 / 06
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.3),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: Text(
                  '${(_currentPage + 1).toString().padLeft(2, '0')} / ${_totalSteps.toString().padLeft(2, '0')}',
                  key: ValueKey<int>(_currentPage),
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  _currentPage == _totalSteps - 1
                      ? 'Final Step'
                      : 'Step ${_currentPage + 1}',
                  key: ValueKey<int>(_currentPage),
                  style: AppTextStyles.caption.copyWith(
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Smooth progress bar line
          Stack(
            children: [
              Container(
                height: 5,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                    height: 5,
                    width: constraints.maxWidth * progress,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0F5132), Color(0xFF10B981)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(3),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Animated Title & Subtitle with gentle cross-fade
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.15),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: Column(
              key: ValueKey<int>(_currentPage),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _stepTitles[_currentPage],
                  style: AppTextStyles.heading1.copyWith(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _stepSubtitles[_currentPage],
                  style: AppTextStyles.bodySmall.copyWith(
                    color: const Color(0xFF64748B),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // STEP 1: What work do you need?
  Widget _buildStep1WorkType() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Prominent Voice Assistant Banner
          _buildVoiceAssistantBanner(),

          Text(
            'Job Title',
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),

          // Large Focusable Input Card
          _buildInputCard(
            child: TextField(
              controller: _titleController,
              style: AppTextStyles.bodyLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
              decoration: const InputDecoration(
                hintText: 'e.g., Grape Harvesting & Sorting',
                hintStyle: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.normal,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                prefixIcon: Icon(Icons.edit_note_rounded, color: AppColors.primary),
              ),
              onChanged: (val) => _formState.title = val,
            ),
          ),

          const SizedBox(height: 24),

          Text(
            'Select Work Category',
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 12),

          // Category Grid Cards with Tactile Scale
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              final cat = _categories[index];
              final isSelected = _formState.category == cat;
              final icon = _categoryIcons[cat] ?? Icons.eco_rounded;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _formState.category = cat;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFECFDF5) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : const Color(0xFFE2E8F0),
                      width: isSelected ? 1.8 : 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isSelected ? 0.06 : 0.02,
                        ),
                        blurRadius: isSelected ? 8 : 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary.withValues(alpha: 0.15)
                              : const Color(0xFFF1F5F9),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icon,
                          size: 18,
                          color: isSelected
                              ? AppColors.primary
                              : const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          cat,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.primaryDark
                                : const Color(0xFF334155),
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // STEP 2: Tell workers about the work
  Widget _buildStep2Description() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Work Details & Requirements',
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 10),

          // Spacious Focusable Card
          _buildInputCard(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _descriptionController,
              maxLines: 7,
              style: AppTextStyles.bodyMedium.copyWith(
                height: 1.5,
                color: const Color(0xFF1E293B),
              ),
              decoration: const InputDecoration(
                hintText:
                    'e.g., Need experienced harvesters for 3 acres of vineyard. Morning tea and afternoon lunch provided on the farm. Bring cutting shears if available.',
                hintStyle: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 13.5,
                  height: 1.5,
                ),
                border: InputBorder.none,
              ),
              onChanged: (val) => _formState.description = val,
            ),
          ),

          const SizedBox(height: 16),

          // Helpful tip card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFDCFCE7)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.lightbulb_rounded,
                  color: Color(0xFF16A34A),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Clear work descriptions and mentions of refreshments or transport attract 40% faster responses from experienced local workers.',
                    style: AppTextStyles.caption.copyWith(
                      color: const Color(0xFF15803D),
                      height: 1.4,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // STEP 3: Where is the work? (Map/Location Card)
  Widget _buildStep3Location() {
    final initialCenter = LatLng(_formState.latitude ?? 19.9975, _formState.longitude ?? 73.7898);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Farm Address / Village Name',
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),

          _buildInputCard(
            child: TextField(
              controller: _locationController,
              style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600),
              decoration: const InputDecoration(
                hintText: 'e.g., Gangapur Road, Nashik',
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                prefixIcon: Icon(Icons.pin_drop_rounded, color: AppColors.primary),
              ),
              onChanged: (val) => _formState.location = val,
            ),
          ),

          const SizedBox(height: 14),

          // Quick Selection Chips & GPS Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Popular Farm Hubs',
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF64748B),
                ),
              ),
              GestureDetector(
                onTap: () async {
                  final res = await LocationService().getCurrentPosition();
                  if (!mounted) return;
                  if (res.isSuccess && res.position != null) {
                    setState(() {
                      _formState.latitude = res.position!.latitude;
                      _formState.longitude = res.position!.longitude;
                      _formState.location = 'Current Farm GPS Location';
                      _locationController.text = 'Current Farm GPS Location';
                    });
                    _showBanner('Farm coordinates set from GPS successfully!');
                  } else {
                    _showBanner(res.displayMessage);
                  }
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.my_location_rounded,
                        size: 14, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(
                      'Use GPS',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _quickLocations.map((loc) {
              final isSelected = _locationController.text == loc;
              return GestureDetector(
                onTap: () {
                  final coords = _quickLocationCoords[loc];
                  setState(() {
                    _locationController.text = loc;
                    _formState.location = loc;
                    if (coords != null) {
                      _formState.latitude = coords.latitude;
                      _formState.longitude = coords.longitude;
                    }
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : const Color(0xFFCBD5E1),
                    ),
                  ),
                  child: Text(
                    loc.split(',')[0],
                    style: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF334155),
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),

          // Visual Location Map Preview
          Text(
            'Map Preview (Workers Arrival Point)',
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),

          Container(
            height: 180,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  FlutterMap(
                    key: ValueKey('${_formState.latitude}_${_formState.longitude}'),
                    options: MapOptions(
                      initialCenter: initialCenter,
                      initialZoom: 13.0,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.krishiment.farmer',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: initialCenter,
                            width: 50,
                            height: 50,
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.agriculture_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    bottom: 10,
                    left: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 16),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _formState.location.isNotEmpty
                                  ? _formState.location
                                  : 'Nashik, Maharashtra',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // STEP 4: When is the work? (Date Cards)
  Widget _buildStep4Dates() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Start Date Card
          Text(
            'Start Date',
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),

          _buildDateCard(
            label: 'WORK COMMENCES',
            date: _formState.startDate,
            icon: Icons.calendar_today_rounded,
            color: AppColors.primary,
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _formState.startDate,
                firstDate: DateTime.now().subtract(const Duration(days: 1)),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (picked != null) {
                setState(() {
                  _formState.startDate = picked;
                  if (_formState.endDate.isBefore(_formState.startDate)) {
                    _formState.endDate = _formState.startDate.add(const Duration(days: 1));
                  }
                });
              }
            },
          ),

          const SizedBox(height: 20),

          // Downward arrow connector
          const Center(
            child: Icon(
              Icons.arrow_downward_rounded,
              color: Color(0xFF94A3B8),
              size: 24,
            ),
          ),

          const SizedBox(height: 10),

          // End Date Card
          Text(
            'End Date',
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),

          _buildDateCard(
            label: 'WORK COMPLETES',
            date: _formState.endDate,
            icon: Icons.event_available_rounded,
            color: AppColors.teal,
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _formState.endDate,
                firstDate: _formState.startDate,
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (picked != null) {
                setState(() {
                  _formState.endDate = picked;
                });
              }
            },
          ),

          const SizedBox(height: 24),

          // Duration summary pill
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: Text(
                'Total Duration: ${_formState.endDate.difference(_formState.startDate).inDays + 1} day(s)',
                style: const TextStyle(
                  color: Color(0xFF047857),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateCard({
    required String label,
    required DateTime date,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final formattedDate =
        '${date.day} ${_monthName(date.month)} ${date.year}';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formattedDate,
                    style: AppTextStyles.heading2.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Text(
                    'Change',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.edit_calendar_rounded, size: 14, color: AppColors.primary),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // STEP 5: How many workers? (Quantity selector with vertical transition)
  Widget _buildStep5Workers() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 10),

          // Premium quantity card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  'WORKFORCE REQUIRED',
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 20),

                // Animated Number with vertical transition
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, anim) {
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.4),
                        end: Offset.zero,
                      ).animate(anim),
                      child: FadeTransition(opacity: anim, child: child),
                    );
                  },
                  child: Text(
                    '${_formState.workersRequired}',
                    key: ValueKey<int>(_formState.workersRequired),
                    style: const TextStyle(
                      fontSize: 68,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primaryDark,
                      height: 1.0,
                    ),
                  ),
                ),

                const SizedBox(height: 6),
                Text(
                  _formState.workersRequired == 1 ? 'Labourer' : 'Labourers',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 28),

                // + and - Tactile Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildRoundQuantityButton(
                      icon: Icons.remove_rounded,
                      onTap: _formState.workersRequired > 1
                          ? () {
                              setState(() {
                                _formState.workersRequired--;
                              });
                            }
                          : null,
                    ),
                    const SizedBox(width: 40),
                    _buildRoundQuantityButton(
                      icon: Icons.add_rounded,
                      onTap: () {
                        setState(() {
                          _formState.workersRequired++;
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Quick selector pills
          Wrap(
            spacing: 10,
            children: [2, 4, 6, 8, 10, 15].map((count) {
              final isSelected = _formState.workersRequired == count;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _formState.workersRequired = count;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : const Color(0xFFCBD5E1),
                    ),
                  ),
                  child: Text(
                    '$count workers',
                    style: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF334155),
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRoundQuantityButton({
    required IconData icon,
    required VoidCallback? onTap,
  }) {
    final isEnabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          color: isEnabled ? const Color(0xFFF1F5F9) : const Color(0xFFF8FAFC),
          shape: BoxShape.circle,
          border: Border.all(
            color: isEnabled ? const Color(0xFFCBD5E1) : const Color(0xFFE2E8F0),
            width: 1.5,
          ),
          boxShadow: isEnabled
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Icon(
          icon,
          size: 28,
          color: isEnabled ? AppColors.primary : const Color(0xFFCBD5E1),
        ),
      ),
    );
  }

  // STEP 6: Payment (Salary)
  Widget _buildStep6Payment() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  'DAILY WAGE RATE (PER WORKER)',
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    fontSize: 12,
                  ),
                ),
                 const SizedBox(height: 16),

                // Animated Currency & Value
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    const Text(
                      '₹',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, anim) => ScaleTransition(
                        scale: anim,
                        child: child,
                      ),
                      child: Text(
                        '${_formState.salary}',
                        key: ValueKey<int>(_formState.salary),
                        style: const TextStyle(
                          fontSize: 58,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      '/ day',
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Custom amount text field
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: TextField(
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                    decoration: const InputDecoration(
                      hintText: 'Enter custom daily rate',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                    ),
                    onChanged: (val) {
                      final parsed = int.tryParse(val);
                      if (parsed != null && parsed > 0) {
                        setState(() {
                          _formState.salary = parsed;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Text(
            'Quick Presets',
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 10),

          // Standard Presets
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _wagePresets.map((wage) {
              final isSelected = _formState.salary == wage;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _formState.salary = wage;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : const Color(0xFFCBD5E1),
                    ),
                  ),
                  child: Text(
                    '₹$wage',
                    style: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF334155),
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // STEP 7: Review your job (Stacked Animated Cards)
  Widget _buildStep7Review() {
    final days = (_formState.endDate.difference(_formState.startDate).inDays + 1).clamp(1, 365);
    final estimatedTotal = _formState.workersRequired * _formState.salary * days;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Total Estimate Banner
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F392B), Color(0xFF1E5E45)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F392B).withValues(alpha: 0.3),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ESTIMATED TOTAL BUDGET',
                      style: TextStyle(
                        color: Color(0xFF34D399),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹$estimatedTotal',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$days day(s) • ${_formState.workersRequired} workers',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Staggered Review Cards with inline Edit jumps
          _buildReviewSectionCard(
            stepIndex: 0,
            icon: Icons.agriculture_rounded,
            title: 'WORK DETAILS',
            subtitle: _formState.title.isNotEmpty ? _formState.title : 'Farm Work',
            detail: _formState.category,
          ),

          const SizedBox(height: 12),

          _buildReviewSectionCard(
            stepIndex: 1,
            icon: Icons.description_rounded,
            title: 'DESCRIPTION',
            subtitle: _formState.description,
            detail: 'Clear instructions for workers',
          ),

          const SizedBox(height: 12),

          _buildReviewSectionCard(
            stepIndex: 2,
            icon: Icons.location_on_rounded,
            title: 'LOCATION',
            subtitle: _formState.location,
            detail: 'Arrival meeting point',
          ),

          const SizedBox(height: 12),

          _buildReviewSectionCard(
            stepIndex: 3,
            icon: Icons.calendar_month_rounded,
            title: 'WHEN',
            subtitle:
                '${_formState.startDate.day} ${_monthName(_formState.startDate.month)} → ${_formState.endDate.day} ${_monthName(_formState.endDate.month)}',
            detail: '$days day(s) duration',
          ),

          const SizedBox(height: 12),

          _buildReviewSectionCard(
            stepIndex: 4,
            icon: Icons.groups_rounded,
            title: 'WORKERS',
            subtitle: '${_formState.workersRequired} workers required',
            detail: 'Direct hire without commission',
          ),

          const SizedBox(height: 12),

          _buildReviewSectionCard(
            stepIndex: 5,
            icon: Icons.currency_rupee_rounded,
            title: 'PAYMENT',
            subtitle: '₹${_formState.salary} / day per worker',
            detail: 'Direct payout to workers',
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildReviewSectionCard({
    required int stepIndex,
    required IconData icon,
    required String title,
    required String subtitle,
    required String detail,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                Text(
                  detail,
                  style: AppTextStyles.caption.copyWith(
                    color: const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => _goToStep(stepIndex),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Edit',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Color(0xFFDC2626), size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _errorMessage ?? 'An error occurred',
              style: const TextStyle(
                color: Color(0xFF991B1B),
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(bool isEdit) {
    final isLast = _currentPage == _totalSteps - 1;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentPage > 0) ...[
            GestureDetector(
              onTap: () => _goToStep(_currentPage - 1),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.arrow_back_rounded, size: 18, color: Color(0xFF475569)),
                    SizedBox(width: 6),
                    Text(
                      'Back',
                      style: TextStyle(
                        color: Color(0xFF475569),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: CinematicButton(
              label: isLast
                  ? (isEdit ? 'Save Changes' : 'Post Job')
                  : 'Continue',
              icon: isLast ? Icons.check_circle_outline_rounded : Icons.arrow_forward_rounded,
              isLoading: _isSubmitting,
              gradient: const LinearGradient(
                colors: [Color(0xFF0F5132), Color(0xFF198754)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              onPressed: () {
                if (!_validateStep(_currentPage)) return;
                if (isLast) {
                  _submitJob();
                } else {
                  _goToStep(_currentPage + 1);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessScreen(bool isEdit) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B281E),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _checkScaleAnimation,
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF10B981), Color(0xFF059669)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF10B981).withValues(alpha: 0.4),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 64,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              FadeTransition(
                opacity: _checkFadeAnimation,
                child: Column(
                  children: [
                    Text(
                      isEdit ? 'Job Updated!' : 'Your job is live',
                      style: AppTextStyles.heading1.copyWith(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Workers can now view your opportunity and submit applications.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: const Color(0xFF94A3B8),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard({
    required Widget child,
    EdgeInsetsGeometry? padding,
  }) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[(month - 1).clamp(0, 11)];
  }
}