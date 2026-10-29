import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/job_provider.dart';
import '../models/job_model.dart';

class JobDetailsScreen extends StatefulWidget {
  const JobDetailsScreen({super.key});

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  @override
  void initState() {
    super.initState();

    // BrowseJobsScreen calls selectJob() before navigating here, so
    // selectedJob is already populated from the in-memory list.
    // fetchJobDetails() is called as a background refresh to pull the
    // latest data from the backend.
    //
    // NOTE: GET /jobs/{id}/ has IsJobOwner permission which returns 403
    // for labour users. The screen will display the already-selected job
    // data while the refresh attempt runs silently. Once the backend
    // adjusts the GET permission, this will also update live data.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final jobId =
          ModalRoute.of(context)?.settings.arguments as String?;
      if (jobId != null) {
        context.read<JobProvider>().fetchJobDetails(jobId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JobProvider>();

    // Show loading spinner only when no job is selected yet.
    if (provider.isLoading && provider.selectedJob == null) {
      return Scaffold(
        appBar: AppBar(title: Text("Job Details")),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Show error only when no job data is available at all.
    if (provider.errorMessage != null && provider.selectedJob == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Job Details")),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  provider.errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    final jobId =
                        ModalRoute.of(context)?.settings.arguments as String?;
                    if (jobId != null) {
                      context.read<JobProvider>().fetchJobDetails(jobId);
                    }
                  },
                  child: const Text("Retry"),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // selectedJob is guaranteed non-null here because selectJob() was
    // called by BrowseJobsScreen before navigation.
    final JobModel job = provider.selectedJob!;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Job Details"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Text(
              job.title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            ListTile(
              leading: const Icon(Icons.person),
              title: const Text("Farmer"),
              subtitle: Text(job.farmerName),
            ),

            ListTile(
              leading: const Icon(Icons.location_on),
              title: const Text("Location"),
              subtitle: Text(job.location),
            ),

            ListTile(
              leading: const Icon(Icons.currency_rupee),
              title: const Text("Daily Wage"),
              subtitle: Text("₹${job.dailyWage}/day"),
            ),

            ListTile(
              leading: const Icon(Icons.calendar_month),
              title: const Text("Duration"),
              subtitle: Text("${job.durationDays} Days"),
            ),

            ListTile(
              leading: const Icon(Icons.groups),
              title: const Text("Workers Needed"),
              subtitle: Text("${job.workersNeeded}"),
            ),

            const SizedBox(height: 20),

            const Text(
              "Description",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(job.description),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: provider.isApplying ||
                        job.status == JobStatus.applied
                    ? null
                    : () async {
                        final success = await context
                            .read<JobProvider>()
                            .applyJob(job.id);

                        if (!context.mounted) return;

                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: Colors.green,
                              content: Text(
                                'Successfully applied for ${job.title}',
                              ),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: Colors.red,
                              content: Text(
                                context.read<JobProvider>().errorMessage ??
                                    'Failed to apply. Please try again.',
                              ),
                            ),
                          );
                        }
                      },

                child: provider.isApplying
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        job.status == JobStatus.applied
                            ? 'Already Applied'
                            : 'Apply Now',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
