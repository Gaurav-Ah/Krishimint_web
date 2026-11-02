import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/job_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../models/job_model.dart';

class MyJobsScreen extends StatefulWidget {
  const MyJobsScreen({super.key});

  @override
  State<MyJobsScreen> createState() => _MyJobsScreenState();
}

class _MyJobsScreenState extends State<MyJobsScreen> {

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      if (!mounted) return;
      context.read<JobProvider>().fetchJobs();
    });
  }

  @override
  Widget build(BuildContext context) {

    final provider = context.watch<JobProvider>();

    final myJobs = provider.jobs.where((job) {
      return job.status == JobStatus.applied ||
          job.status == JobStatus.accepted;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        title: const Text("My Jobs"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),

      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : myJobs.isEmpty
              ? const Center(
                  child: Text(
                    "No Jobs Found",
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(15),
                  itemCount: myJobs.length,
                  itemBuilder: (context, index) {

                    final job = myJobs[index];

                    return Card(
                      elevation: 4,
                      margin: const EdgeInsets.only(bottom: 15),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),

                      child: Padding(
                        padding: const EdgeInsets.all(16),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [

                            Text(
                              job.title,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Text("Farmer : ${job.farmerName}"),

                            const SizedBox(height: 8),

                            Text("Location : ${job.location}"),

                            const SizedBox(height: 8),

                            Text(
                              "₹${job.dailyWage}/day",
                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 15),

                            Chip(
                              label: Text(job.status.name.toUpperCase()),
                              backgroundColor:
                                  job.status == JobStatus.applied
                                      ? Colors.orange.shade100
                                      : Colors.green.shade100,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}