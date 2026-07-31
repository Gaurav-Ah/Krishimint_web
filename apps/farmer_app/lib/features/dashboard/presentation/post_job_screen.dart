import 'package:flutter/material.dart';
import '../models/job_model.dart';
import '../services/job_service.dart';
import 'package:dio/dio.dart';

class PostJobScreen extends StatefulWidget {
  final JobModel? job;

  const PostJobScreen({
    super.key,
    this.job,
  });

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController wageController = TextEditingController();
  final TextEditingController workersController = TextEditingController();
  final JobService _jobService = JobService();

  bool _isLoading = false;
  @override
  void initState() {
    super.initState();

    if (widget.job != null) {
      titleController.text = widget.job!.title;
      descriptionController.text = widget.job!.description;
      locationController.text = widget.job!.location;
      wageController.text = widget.job!.salary;
      workersController.text =
          widget.job!.workersRequired.toString();
    }
  }
  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    wageController.dispose();
    workersController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.job == null ? "Post a New Job" : "Edit Job",
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
          child: ListView(
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: "Job Title",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: "Description",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: locationController,
                decoration: InputDecoration(
                  labelText: "Location",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: wageController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Daily Wage",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: workersController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Number of Workers",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: () async {
                  if (titleController.text.isEmpty ||
                    descriptionController.text.isEmpty ||
                    locationController.text.isEmpty ||
                    wageController.text.isEmpty ||
                    workersController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please fill all fields"),
                        ),
                      );
                      return;
                    }

                    setState(() {
                      _isLoading = true;
                    });

                    try {
                      Response response;

                      if (widget.job == null) {
                        response = await _jobService.createJob({
                          "title": titleController.text,
                          "description": descriptionController.text,
                          "category": "General",
                          "location": locationController.text,
                          "salary": int.parse(wageController.text),
                          "workers_required": int.parse(workersController.text),
                          "start_date": DateTime.now().toIso8601String().split("T")[0],
                          "end_date": DateTime.now()
                            .add(const Duration(days: 1))
                            .toIso8601String()
                            .split("T")[0],
                          });
                      } else {
                          response = await _jobService.updateJob(
                            widget.job!.id,
                            {
                              "title": titleController.text,
                              "description": descriptionController.text,
                              "category": "General",
                              "location": locationController.text,
                              "salary": int.parse(wageController.text),
                              "workers_required": int.parse(workersController.text),
                              "start_date": widget.job!.startDate,
                              "end_date": widget.job!.endDate,
                            },
                          );
                        }
                    } on DioException catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              e.response?.data.toString() ?? "Failed to post job",
                            ),
                          ),
                        );
                      } finally {
                          if (mounted) {
                            setState(() {
                              _isLoading = false;
                            });
                          }
                        }
                  },
                child: _isLoading
                  ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                  : Text(
                      widget.job == null ? "Post Job" : "Update Job",
                    )
              ),
            ],
          ),
        ),
      ),
    );
  }
}