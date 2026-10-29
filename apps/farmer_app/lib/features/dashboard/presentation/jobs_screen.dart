import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../widgets/recent_job_card.dart';
import '../widgets/stats_card.dart';
import '../models/job_model.dart';
import '../services/job_service.dart';
import 'job_details_screen.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
  
}

class _JobsScreenState extends State<JobsScreen> {
  int _selectedFilter = 0;
  final JobService _jobService = JobService();

    List<JobModel> _jobs = [];

    bool _isLoading = true;
  static const List<String> _filters = ['All', 'Active', 'Completed', 'Pending'];
  @override
  void initState() {
    super.initState();
    _loadJobs();
  }
  Future<void> _loadJobs() async {
    try {
      final response = await _jobService.getJobs();
      dynamic raw = response.data;
      List data = [];
      if (raw is Map && raw.containsKey('data') && raw['data'] is List) {
        data = raw['data'];
      } else if (raw is List) {
        data = raw;
      }

      final parsed = <JobModel>[];
      for (final item in data) {
        try {
          if (item is Map<String, dynamic>) {
            parsed.add(JobModel.fromJson(item));
          } else if (item is Map) {
            parsed.add(JobModel.fromJson(Map<String, dynamic>.from(item)));
          }
        } catch (err) {
          debugPrint('Error parsing job item: $err');
        }
      }

      if (mounted) {
        setState(() {
          _jobs = parsed;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error in _loadJobs: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth > 600 ? screenWidth * 0.1 : 20.0;
    final filteredJobs = _selectedFilter == 0
      ? _jobs
      : _jobs.where((job) {
        switch (_selectedFilter) {
          case 1:
            return job.status.toUpperCase() == "OPEN";

          case 2:
            return job.status.toUpperCase() == "COMPLETED";

          case 3:
            return job.status.toUpperCase() == "CANCELLED";

          default:
            return true;
        }
      }).toList();
    if (_isLoading) {
        return const Center(
            child: CircularProgressIndicator(),
        );
    }
    return RefreshIndicator(
        onRefresh: _loadJobs,
        child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 20,
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    Text('My Jobs', style: AppTextStyles.heading1),
                    const SizedBox(height: 16),
                    Row(
                        children: [
                            Expanded(
                                child: StatsCard(
                                    label: 'Active Jobs',
                                    value: _jobs
                                        .where((e) => e.status.toUpperCase() == "OPEN")
                                        .length
                                        .toString(),
                                    icon: Icons.work_history_rounded,
                                    color: AppColors.secondary,
                                ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                                child: StatsCard(
                                    label: 'Completed',
                                    value: _jobs
                                        .where((e) => e.status.toUpperCase() == "COMPLETED")
                                        .length
                                        .toString(),
                                    icon: Icons.check_circle_rounded,
                                    color: AppColors.primary,
                                ),
                            ),
                        ], 
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                        height: 40,
                        child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _filters.length,
                            separatorBuilder: (context, index) => const SizedBox(width: 10),
                            itemBuilder: (context, index) {
                                final isSelected = _selectedFilter == index;
                                return ChoiceChip(
                                    label: Text(_filters[index]),
                                    selected: isSelected,
                                    onSelected: (_) => setState(() => _selectedFilter = index),
                                    labelStyle: AppTextStyles.caption.copyWith(
                                        color: isSelected ? Colors.white : AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                    ),
                                    selectedColor: AppColors.primary,
                                    backgroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                        side: BorderSide(
                                            color: isSelected
                                                ? AppColors.primary
                                                : Colors.black.withValues(alpha:0.08),
                                        ),
                                    ),
                                    showCheckmark: false,
                                );
                            },
                        ),
                    ),
                    const SizedBox(height: 20),
                    if (filteredJobs.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          child: Column(
                            children: [
                              Icon(Icons.work_outline_rounded, size: 52, color: Colors.grey.shade400),
                              const SizedBox(height: 12),
                              Text(
                                'No jobs found',
                                style: AppTextStyles.bodyLarge.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF475569),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Post a new job or try changing the filter above.',
                                style: AppTextStyles.caption.copyWith(
                                  color: const Color(0xFF94A3B8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredJobs.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                            final job = filteredJobs[index];
                            return RecentJobCard(
                                title: job.title,
                                date: job.startDate,
                                workersCount: job.workersRequired,
                                status: job.jobStatus,
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => JobDetailsScreen(job: job),
                                    ),
                                  );

                                  _loadJobs();
                                },
                            );
                        },
                      ),
                ],
            ),
        ),
    );
  }
}

// class _JobData {
//   final String title;
//   final String date;
//   final int workersCount;
//   final JobStatus status;

//   const _JobData({
//     required this.title,
//     required this.date,
//     required this.workersCount,
//     required this.status,
//   });
// }
// List<JobModel> _jobs = [];
// bool _isLoading = true;

// final JobService _jobService = JobService();

// const List<_JobData> _mockAllJobs = [
//   _JobData(
//     title: 'Wheat Harvesting',
//     date: 'Jul 06',
//     workersCount: 4,
//     status: JobStatus.completed,
//   ),
//   _JobData(
//     title: 'Field Irrigation Setup',
//     date: 'Jul 08',
//     workersCount: 2,
//     status: JobStatus.open,
//   ),
//   _JobData(
//     title: 'Cotton Sowing',
//     date: 'Jul 10',
//     workersCount: 6,
//     status: JobStatus.open,
//   ),
//   _JobData(
//     title: 'Sugarcane Cutting',
//     date: 'Jun 28',
//     workersCount: 8,
//     status: JobStatus.completed,
//   ),
//   _JobData(
//     title: 'Pesticide Spraying',
//     date: 'Jun 20',
//     workersCount: 3,
//     status: JobStatus.completed,
//   ),
// ];