import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/job_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../models/job_model.dart';

class BrowseJobsScreen extends StatefulWidget {
  const BrowseJobsScreen({super.key});

  @override
  State<BrowseJobsScreen> createState() => _BrowseJobsScreenState();
}

class _BrowseJobsScreenState extends State<BrowseJobsScreen> {
  final TextEditingController searchController = TextEditingController();

  String search = "";

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      if (!mounted) return;
      context.read<JobProvider>().fetchJobs();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JobProvider>();

    final jobs = provider.jobs.where((job) {
      return job.title.toLowerCase().contains(search.toLowerCase()) ||
          job.location.toLowerCase().contains(search.toLowerCase()) ||
          job.farmerName.toLowerCase().contains(search.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Browse Jobs"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : provider.errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 48, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(
                          provider.errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () =>
                              context.read<JobProvider>().fetchJobs(),
                          child: const Text("Retry"),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(15),
                      child: TextField(
                        controller: searchController,
                        decoration: InputDecoration(
                          hintText: "Search Job",
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            search = value;
                          });
                        },
                      ),
                    ),

                    Expanded(
                      child: jobs.isEmpty
                          ? const Center(
                              child: Text(
                                "No Jobs Found",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(15),
                              itemCount: jobs.length,
                              itemBuilder: (context, index) {
                                final job = jobs[index];

                                return Card(
                                  elevation: 4,
                                  margin: const EdgeInsets.only(bottom: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          job.title,
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),

                                        const SizedBox(height: 12),

                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.person,
                                              size: 18,
                                              color: Colors.blue,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(job.farmerName),
                                          ],
                                        ),

                                        const SizedBox(height: 8),

                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.location_on,
                                              size: 18,
                                              color: Colors.red,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(job.location),
                                          ],
                                        ),

                                        const SizedBox(height: 8),

                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.currency_rupee,
                                              size: 18,
                                              color: Colors.green,
                                            ),
                                            Text(
                                              "${job.dailyWage}/day",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.green,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: 8),

                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.calendar_today,
                                              size: 18,
                                              color: Colors.orange,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              "${job.durationDays} Days",
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: 16),

                                        Row(
                                          children: [
                                            Expanded(
                                              child: OutlinedButton.icon(
                                                icon: const Icon(
                                                  Icons.visibility,
                                                ),
                                                label: const Text(
                                                  "View Details",
                                                ),
                                                onPressed: () {
                                                  // Select the job in the
                                                  // provider so JobDetailsScreen
                                                  // can find it by ID.
                                                  context
                                                      .read<JobProvider>()
                                                      .selectJob(job.id);

                                                  Navigator.pushNamed(
                                                    context,
                                                    '/job-details',
                                                    arguments: job.id,
                                                  );
                                                },
                                              ),
                                            ),

                                            const SizedBox(width: 10),

                                            Expanded(
                                              child: ElevatedButton.icon(
                                                style:
                                                    ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      job.status == JobStatus.applied
                                                          ? Colors.grey
                                                          : AppColors.primary,
                                                ),
                                                icon: provider.isApplying
                                                    ? const SizedBox(
                                                        width: 16,
                                                        height: 16,
                                                        child: CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          color: Colors.white,
                                                        ),
                                                      )
                                                    : const Icon(
                                                        Icons.check,
                                                        color: Colors.white,
                                                      ),
                                                label: Text(
                                                  job.status == JobStatus.applied
                                                      ? "Applied"
                                                      : "Apply",
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                onPressed: provider.isApplying ||
                                                        job.status ==
                                                            JobStatus.applied
                                                    ? null
                                                    : () async {
                                                        final success =
                                                            await context
                                                                .read<
                                                                    JobProvider>()
                                                                .applyJob(
                                                                    job.id);

                                                        if (!context.mounted) {
                                                          return;
                                                        }

                                                        if (success) {
                                                          ScaffoldMessenger.of(
                                                                  context)
                                                              .showSnackBar(
                                                            SnackBar(
                                                              backgroundColor:
                                                                  Colors.green,
                                                              content: Text(
                                                                "Applied for ${job.title}",
                                                              ),
                                                            ),
                                                          );
                                                        } else {
                                                          ScaffoldMessenger.of(
                                                                  context)
                                                              .showSnackBar(
                                                            SnackBar(
                                                              backgroundColor:
                                                                  Colors.red,
                                                              content: Text(
                                                                context
                                                                        .read<
                                                                            JobProvider>()
                                                                        .errorMessage ??
                                                                    'Failed to apply.',
                                                              ),
                                                            ),
                                                          );
                                                        }
                                                      },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}