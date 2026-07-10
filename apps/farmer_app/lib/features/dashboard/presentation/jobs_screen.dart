import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../widgets/recent_job_card.dart';
import '../widgets/stats_card.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  int _selectedFilter = 0;

  static const List<String> _filters = ['All', 'Active', 'Completed', 'Pending'];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth > 600 ? screenWidth * 0.1 : 20.0;
    final filteredJobs = _selectedFilter == 0

        ? _mockAllJobs
        : _mockAllJobs.where((job) {
            switch (_selectedFilter) {
                case 1:
                    return job.status == JobStatus.inProgress;
                case 2:
                    return job.status == JobStatus.completed;
                case 3:
                    return job.status == JobStatus.pending;
                default:
                    return true;
            }
      }).toList();

    return RefreshIndicator(
        onRefresh: () async {
            // TODO: Refresh jobs
        },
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
                                    value: '3',
                                    icon: Icons.work_history_rounded,
                                    color: AppColors.secondary,
                                ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                                child: StatsCard(
                                    label: 'Completed',
                                    value: '12',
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
                    ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredJobs.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                            final job = filteredJobs[index];
                            return RecentJobCard(
                                title: job.title,
                                date: job.date,
                                workersCount: job.workersCount,
                                status: job.status,
                                onTap: () {},
                            );
                        },
                    ),
                ],
            ),
        ),
    );
  }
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

const List<_JobData> _mockAllJobs = [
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
    status: JobStatus.inProgress,
  ),
  _JobData(
    title: 'Cotton Sowing',
    date: 'Jul 10',
    workersCount: 6,
    status: JobStatus.pending,
  ),
  _JobData(
    title: 'Sugarcane Cutting',
    date: 'Jun 28',
    workersCount: 8,
    status: JobStatus.completed,
  ),
  _JobData(
    title: 'Pesticide Spraying',
    date: 'Jun 20',
    workersCount: 3,
    status: JobStatus.completed,
  ),
];