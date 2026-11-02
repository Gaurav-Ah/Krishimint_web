import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../widgets/weather_card.dart';
import '../widgets/farmer_search_bar.dart';
import '../widgets/farmer_action_card.dart';
import '../widgets/my_jobs_summary_card.dart';
import '../widgets/nearby_workers_map_card.dart';
import '../widgets/labour_card.dart';
import '../widgets/recent_job_card.dart';
import 'government_schemes_screen.dart';
import 'post_job_screen.dart';
import 'hire_labour_screen.dart';
import 'my_jobs_screen.dart';
import '../../worker_map/worker_map_screen.dart';
import 'crop_market_screen.dart';
import '../widgets/crop_market_preview_card.dart';
import '../services/dashboard_service.dart';
import '../services/job_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final DashboardService _dashboardService = DashboardService();
  final JobService _jobService = JobService();

  List<dynamic> jobs = [];
  Map<String, dynamic>? dashboardData;
  bool isLoading = true;

  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));

    _loadDashboard();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboard() async {
    try {
      final dashboardResponse = await _dashboardService.getDashboard();
      final jobsResponse = await _jobService.getJobs();

      if (mounted) {
        setState(() {
          if (dashboardResponse.data['success'] == true) {
            dashboardData = dashboardResponse.data['data'];
          }

          if (jobsResponse.data['success'] == true) {
            jobs = jobsResponse.data['data'];
          }

          isLoading = false;
        });
        _animController.forward();
      }
    } catch (e) {
      debugPrint(e.toString());
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        _animController.forward();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
          ),
        ),
      );
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth > 600 ? screenWidth * 0.12 : 20.0;

    // Calculate live job counts from backend data
    final int activeJobsCount = dashboardData?['stats']?['active_jobs'] ??
        jobs
            .where((j) =>
                (j['status'] ?? '').toString().toUpperCase() == 'OPEN')
            .length;

    final int pastJobsCount = jobs
        .where((j) =>
            (j['status'] ?? '').toString().toUpperCase() == 'COMPLETED')
        .length;

    final labourers = _mockLabourers;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        await _loadDashboard();
      },
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 18,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Bar
                FarmerSearchBar(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HireLabourScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),

                // Primary Quick Action Cards Side-by-Side
                Row(
                  children: [
                    Expanded(
                      child: FarmerActionCard(
                        title: 'Find Workers',
                        subtitle: 'Search skilled labour',
                        icon: Icons.groups_rounded,
                        iconColor: AppColors.teal,
                        badgeBackgroundColor:
                            AppColors.teal.withValues(alpha: 0.12),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HireLabourScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: FarmerActionCard(
                        title: 'Post a Job',
                        subtitle: 'Hire for your farm',
                        icon: Icons.add_business_rounded,
                        iconColor: AppColors.primary,
                        badgeBackgroundColor:
                            AppColors.primary.withValues(alpha: 0.12),
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PostJobScreen(),
                            ),
                          );
                          if (result == true) {
                            await _loadDashboard();
                          }
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Live My Jobs Summary (Active & Past counts)
                MyJobsSummaryCard(
                  activeCount: activeJobsCount,
                  pastCount: pastJobsCount,
                  onActiveTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MyJobsScreen(),
                      ),
                    );
                  },
                  onPastTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MyJobsScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Nearby Workers Interactive Map Card
                NearbyWorkersMapCard(
                  jobId: jobs.isNotEmpty ? jobs.first['id']?.toString() : null,
                  jobTitle: jobs.isNotEmpty ? jobs.first['title']?.toString() : null,
                  onViewOnMap: () {
                    final firstJob = jobs.isNotEmpty ? jobs.first : null;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WorkerMapScreen(
                          jobId: firstJob?['id']?.toString(),
                          jobTitle: firstJob?['title']?.toString(),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Real-Time Crop Market Intelligence & Price Forecasting Card
                CropMarketPreviewCard(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CropMarketScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Weather Widget
                const WeatherCard(),

                const SizedBox(height: 24),

                // Government Schemes & Subsidies Feature Card
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const GovernmentSchemesScreen(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0F392B), Color(0xFF1E5E45)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0F392B).withValues(alpha: 0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.account_balance_rounded,
                            color: Color(0xFF34D399),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Government Schemes',
                                    style: AppTextStyles.heading3.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE59819),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'NEW',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Explore subsidies, grants & soil support',
                                style: AppTextStyles.caption.copyWith(
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.white70,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Nearby Labourers List
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Available Labourers',
                      style: AppTextStyles.heading3.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HireLabourScreen(),
                          ),
                        );
                      },
                      child: Text(
                        'See all',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                SizedBox(
                  height: 220,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: labourers.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final labourer = labourers[index];
                      return LabourCard(
                        name: labourer.name,
                        skill: labourer.skill,
                        rating: labourer.rating,
                        distanceKm: labourer.distanceKm,
                        isAvailable: labourer.isAvailable,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HireLabourScreen(),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),

                const SizedBox(height: 24),

                // Recent Jobs
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Jobs',
                      style: AppTextStyles.heading3.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MyJobsScreen(),
                          ),
                        );
                      },
                      child: Text(
                        'See all',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                if (jobs.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Center(
                      child: Text(
                        'No jobs posted yet. Tap "Post a Job" to hire workers.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: jobs.take(3).length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final job = jobs[index];
                      return RecentJobCard(
                        title: job['title'] ?? '',
                        date: job['start_date'] ?? '',
                        workersCount: job['workers_required'] ?? 0,
                        status: _getJobStatus(job['status']),
                        onTap: () {},
                      );
                    },
                  ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

JobStatus _getJobStatus(String? status) {
  switch (status?.toUpperCase()) {
    case 'OPEN':
      return JobStatus.open;
    case 'COMPLETED':
      return JobStatus.completed;
    case 'CANCELLED':
      return JobStatus.cancelled;
    default:
      return JobStatus.open;
  }
}

class _LabourerData {
  final String name;
  final String skill;
  final double rating;
  final double distanceKm;
  final bool isAvailable;

  const _LabourerData({
    required this.name,
    required this.skill,
    required this.rating,
    required this.distanceKm,
    required this.isAvailable,
  });
}

const List<_LabourerData> _mockLabourers = [
  _LabourerData(
    name: 'Ramesh Patil',
    skill: 'Harvesting',
    rating: 4.8,
    distanceKm: 1.2,
    isAvailable: true,
  ),
  _LabourerData(
    name: 'Suresh Jadhav',
    skill: 'Sowing',
    rating: 4.6,
    distanceKm: 2.5,
    isAvailable: true,
  ),
  _LabourerData(
    name: 'Ganesh More',
    skill: 'Irrigation',
    rating: 4.9,
    distanceKm: 3.1,
    isAvailable: false,
  ),
  _LabourerData(
    name: 'Vishal Pawar',
    skill: 'Spraying',
    rating: 4.5,
    distanceKm: 4.0,
    isAvailable: true,
  ),
];
