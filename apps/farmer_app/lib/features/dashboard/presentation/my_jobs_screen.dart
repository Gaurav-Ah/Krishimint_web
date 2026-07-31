import 'package:flutter/material.dart';
import '../services/job_service.dart';

class MyJobsScreen extends StatefulWidget {
  const MyJobsScreen({super.key});

  @override
  State<MyJobsScreen> createState() => _MyJobsScreenState();
}

class _MyJobsScreenState extends State<MyJobsScreen> {
  final JobService _jobService = JobService();

  List<dynamic> jobs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  Future<void> _loadJobs() async {
    try {
      final response = await _jobService.getJobs();

      if (response.data["success"] == true) {
        setState(() {
          jobs = response.data["data"];
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint(e.toString());

      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _deleteJob(String id) async {
    await _jobService.deleteJob(id);

    _loadJobs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Jobs"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: _loadJobs,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: jobs.length,
                itemBuilder: (context, index) {
                  final job = jobs[index];

                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.work),
                      title: Text(job["title"] ?? ""),
                      subtitle: Text(
                        "${job["workers_required"]} Workers • ${job["status"]}",
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == "delete") {
                            _deleteJob(job["id"]);
                          }

                          if (value == "edit") {
                            // Next step
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: "edit",
                            child: Text("Edit"),
                          ),
                          PopupMenuItem(
                            value: "delete",
                            child: Text("Delete"),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}