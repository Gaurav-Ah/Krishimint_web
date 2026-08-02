import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/job_provider.dart';
import '../models/job_model.dart';

class JobDetailsScreen extends StatelessWidget {
  const JobDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final String jobId =
        ModalRoute.of(context)!.settings.arguments as String;

    final provider = context.read<JobProvider>();

    final JobModel job = provider.jobs.firstWhere(
      (element) => element.id == jobId,
    );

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
                onPressed: () {

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Application Submitted"),
                    ),
                  );

                },

                child: const Text("Apply Now"),
              ),
            )
          ],
        ),
      ),
    );
  }
}