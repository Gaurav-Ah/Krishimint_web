import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
// import 'package:farmer_app/features/worker_map/worker_map_screen.dart'; // Removed unused import
import '../models/job_model.dart';
import '../services/job_service.dart';
import 'post_job_screen.dart';

class JobDetailsScreen extends StatefulWidget {
  final JobModel job;

  const JobDetailsScreen({
    super.key,
    required this.job,
  });

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  final JobService _jobService = JobService();

  bool _isDeleting = false;

  Color _statusColor() {
    switch (widget.job.status.toUpperCase()) {
      case "OPEN":
        return Colors.green;
      case "COMPLETED":
        return Colors.blue;
      case "CANCELLED":
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Future<void> _deleteJob() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Job"),
        content: const Text(
          "Are you sure you want to delete this job?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      await _jobService.deleteJob(widget.job.id);

      if (!mounted) return;

      Navigator.pop(context, true);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Job deleted successfully"),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        title: const Text("Job Details"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            if (widget.job.jobImage != null &&
                widget.job.jobImage!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  widget.job.jobImage!,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),

            if (widget.job.jobImage != null &&
                widget.job.jobImage!.isNotEmpty)
              const SizedBox(height: 20),

            Text(
              widget.job.title,
              style: AppTextStyles.heading1,
            ),

            const SizedBox(height: 10),

            Row(
              children: [

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor().withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    widget.job.status,
                    style: TextStyle(
                      color: _statusColor(),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const Spacer(),

                const Icon(
                  Icons.location_on,
                  size: 18,
                  color: AppColors.primary,
                ),

                const SizedBox(width: 4),

                Expanded(
                  child: Text(
                    widget.job.location,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [

                    _buildInfoRow(
                      Icons.category,
                      "Category",
                      widget.job.category,
                    ),

                    const Divider(height: 24),

                    _buildInfoRow(
                      Icons.currency_rupee,
                      "Salary",
                      widget.job.salary,
                    ),

                    const Divider(height: 24),

                    _buildInfoRow(
                      Icons.people,
                      "Workers",
                      "${widget.job.workersHired}/${widget.job.workersRequired}",
                    ),

                    const Divider(height: 24),

                    _buildInfoRow(
                      Icons.calendar_today,
                      "Start Date",
                      widget.job.startDate,
                    ),

                    const Divider(height: 24),

                    _buildInfoRow(
                      Icons.event,
                      "End Date",
                      widget.job.endDate,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              "Description",
              style: AppTextStyles.heading2,
            ),

            const SizedBox(height: 10),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                widget.job.description,
                style: AppTextStyles.bodyMedium,
              ),
            ),

            const SizedBox(height: 30),
            SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                    icon: const Icon(Icons.edit),
                    label: const Text("Edit Job"),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                        ),
                    ),
                    onPressed: () async {
                        final navigator = Navigator.of(context);
                        final updated = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                                builder: (_) => PostJobScreen(
                                    job: widget.job,
                                ),
                            ),
                        );

                        if (updated == true) {
                          navigator.pop(true);
                        }
                     },
                 ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.people),
                  label: const Text("View Applicants"),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Applicants screen coming soon"),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: _isDeleting
                    ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.delete),
                label: const Text("Delete Job"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _isDeleting ? null : _deleteJob,
                ),
              ),

          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.primary,
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Text(
            title,
            style: AppTextStyles.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTextStyles.bodyMedium,
          ),
        ),
      ],
    );
  }
}