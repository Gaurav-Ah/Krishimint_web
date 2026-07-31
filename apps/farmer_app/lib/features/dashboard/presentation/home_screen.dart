import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../widgets/weather_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/labour_card.dart';
import '../widgets/recent_job_card.dart';
import '../widgets/stats_card.dart';
import 'post_job_screen.dart';
import 'hire_labour_screen.dart';
import '../models/job_model.dart';
import 'my_jobs_screen.dart';
import '../services/dashboard_service.dart';
import '../services/job_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

@override
State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<JobModel> postedJobs = [];
  final DashboardService _dashboardService = DashboardService();
  final JobService _jobService = JobService();
  List<dynamic> jobs = [];
  Map<String, dynamic>? dashboardData;
  bool isLoading = true;
  Future<void> _loadDashboard() async {
    try {
      final dashboardResponse = await _dashboardService.getDashboard();
      final jobsResponse = await _jobService.getJobs();

      setState(() {
        if (dashboardResponse.data["success"] == true) {
          dashboardData = dashboardResponse.data["data"];
        }

        if (jobsResponse.data["success"] == true) {
          jobs = jobsResponse.data["data"];
        }

        isLoading = false;
      });
    } catch (e) {
      debugPrint(e.toString());

      setState(() {
        isLoading = false;
      });
    }
  }
  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
  return const Scaffold(
    body: Center(
      child: CircularProgressIndicator(),
    ),
  );
  }
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth > 600 ? screenWidth * 0.1 : 20.0;
//     final jobs = [
//   ..._mockJobs,
//   ...postedJobs.map(
//     (job) => _JobData(
//       title: job.title,
//       date: "Today",
//       workersCount: int.tryParse(job.workers) ?? 0,
//       status: JobStatus.pending,
//     ),
//   ),
// ];
    final labourers = _mockLabourers;
    return RefreshIndicator(
        onRefresh: () async {
            await _loadDashboard();
        },
        child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 20,
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    const WeatherCard(),
                    const SizedBox(height: 20),

                    Row(
                        children: [
                            Expanded(
                                child: StatsCard(
                                    label: 'Active Jobs',
                                    value: dashboardData?["stats"]["active_jobs"].toString() ?? "0",
                                    icon: Icons.work,
                                ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                                child: StatsCard(
                                    label: 'Workers',
                                    value: dashboardData?["stats"]["workers"].toString() ?? "0",
                                    icon: Icons.groups,
                                    color: AppColors.secondary,
                                ),
                            ),
                        ],
                    ),
                    const SizedBox(height: 24),
                    _PostJobButton(
                        onPressed: () async {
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
                    const SizedBox(height: 28),
                    Text('Quick Actions', style: AppTextStyles.heading3),
                    const SizedBox(height: 14),
                    GridView.count(
                        crossAxisCount: screenWidth > 600 ? 4 : 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.95,
                        children: [
                            QuickActionCard(
                                icon: Icons.groups_rounded,
                                label: 'Hire Labour',
                                iconColor: AppColors.primary,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const HireLabourScreen(),
                                    ),
                                  );
                                },
                            ),
                            QuickActionCard(
                                icon: Icons.work_history_rounded,
                                label: 'Active Jobs',
                                iconColor: AppColors.secondary,
                                onTap: () {},
                            ),
                            QuickActionCard(
                                icon: Icons.payments_rounded,
                                label: 'Payments',
                                iconColor: AppColors.primary,
                                onTap: () {},
                            ),
                            QuickActionCard(
                                icon: Icons.history_rounded,
                                label: 'History',
                                iconColor: AppColors.secondary,
                                onTap: () {},
                            ),
                        ],
                    ),
                    const SizedBox(height: 28),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                            Text('Nearby Labourers', style: AppTextStyles.heading3),
                            TextButton(
                                onPressed: () {},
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
                        height: 205,
                        child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: labourers.length,
                            separatorBuilder: (context, index) => const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                                final labourer = labourers[index];
                                return LabourCard(
                                    name: labourer.name,
                                    skill: labourer.skill,
                                    rating: labourer.rating,
                                    distanceKm: labourer.distanceKm,
                                    isAvailable: labourer.isAvailable,
                                    onTap: () {},
                                );
                            },
                        ),
                    ),
                    const SizedBox(height: 28),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                            Text('Recent Jobs', style: AppTextStyles.heading3),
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
                    ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: jobs.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                            final job = jobs[index];
                            return RecentJobCard(
                                title: job["title"] ?? "",
                                date: job["start_date"] ?? "",
                                workersCount: job["workers_required"] ?? 0,
                                status: _getJobStatus(job["status"]),
                                onTap: () {},
                            );
                        },
                    ),
                    const SizedBox(height: 20),
                ],
            ),
        ),
    );
  }
}

class _PostJobButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _PostJobButton({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        icon: const Icon(Icons.add_circle_outline_rounded),
        label: Text(
          'Post a Job',
          style: AppTextStyles.bodyLarge.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
    );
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

class _JobData {
  final String title;
  final String date;
  final int workersCount;
  final JobStatus status;

  const _JobData({
    required this.title,
    required this.date,
    required this.workersCount,
    required this.status,
  });
}
JobStatus _getJobStatus(String? status) {
  switch (status) {
    case "OPEN":
      return JobStatus.open;

    // case "IN_PROGRESS":
    //   return JobStatus.inProgress;

    case "COMPLETED":
      return JobStatus.completed;
    case "CANCELLED":
      return JobStatus.cancelled;

    default:
      return JobStatus.open;
  }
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

const List<_JobData> _mockJobs = [
  _JobData(
    title: 'Wheat Harvesting',
    date: 'Jul 06',
    workersCount: 4,
    status: JobStatus.completed,
  ),
  _JobData(
    title: 'Field Irrigation Setup',
    date: 'Jul 08',
    workersCount: 2,
    status: JobStatus.open,
  ),
  _JobData(
    title: 'Cotton Sowing',
    date: 'Jul 10',
    workersCount: 6,
    status: JobStatus.open,
  ),
];
