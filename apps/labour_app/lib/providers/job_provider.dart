import 'package:flutter/material.dart';

import '../features/dashboard/models/job_model.dart';
import '../mock/mock_jobs.dart';

class JobProvider extends ChangeNotifier {
  List<JobModel> _jobs = [];
  JobModel? _selectedJob;

  bool _isLoading = false;
  bool _isApplying = false;

  // Getters
  List<JobModel> get jobs => _jobs;
  JobModel? get selectedJob => _selectedJob;
  bool get isLoading => _isLoading;
  bool get isApplying => _isApplying;

  /// Load all jobs
  Future<void> fetchJobs() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    _jobs = List.from(mockJobs);

    _isLoading = false;
    notifyListeners();
  }

  /// Load one job
  Future<void> fetchJobDetails(String jobId) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 300));

    _selectedJob = _jobs.firstWhere(
      (job) => job.id == jobId,
      orElse: () => mockJobs.first,
    );

    _isLoading = false;
    notifyListeners();
  }

  /// Apply Job
  Future<bool> applyJob(String jobId) async {
    _isApplying = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    final index = _jobs.indexWhere((job) => job.id == jobId);

    if (index != -1) {
      _jobs[index] = _jobs[index].copyWith(
        status: JobStatus.applied,
      );
    }

    if (_selectedJob != null) {
      _selectedJob = _selectedJob!.copyWith(
        status: JobStatus.applied,
      );
    }

    _isApplying = false;
    notifyListeners();

    return true;
  }

  Future<void> refreshJobs() async {
    await fetchJobs();
  }
}