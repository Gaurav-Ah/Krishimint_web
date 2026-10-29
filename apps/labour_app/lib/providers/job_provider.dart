import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../core/services/job_service.dart';
import '../features/dashboard/models/job_model.dart';

class JobProvider extends ChangeNotifier {
  final JobService _jobService = JobService();

  List<JobModel> _jobs = [];
  JobModel? _selectedJob;

  bool _isLoading = false;
  bool _isApplying = false;
  String? _errorMessage;

  // Getters
  List<JobModel> get jobs => _jobs;
  JobModel? get selectedJob => _selectedJob;
  bool get isLoading => _isLoading;
  bool get isApplying => _isApplying;
  String? get errorMessage => _errorMessage;

  /// Fetch all open jobs from the backend.
  /// Backend: GET /api/v1/jobs/
  /// Response envelope: { success, message, data: [ ...job objects... ] }
  Future<void> fetchJobs() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _jobService.getJobs();

      // APIResponse envelope: { success: true, message: "...", data: [...] }
      final List<dynamic> raw =
          (response.data['data'] as List<dynamic>?) ?? [];

      _jobs = raw
          .map((item) => JobModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message']?.toString() ??
          'Failed to load jobs. Check your connection.';
      _jobs = [];
    } on Exception {
      _errorMessage = 'Something went wrong. Please try again.';
      _jobs = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Select a job from the already-loaded list by ID.
  /// Instant — no API call. Used by BrowseJobsScreen before navigation.
  void selectJob(String jobId) {
    _selectedJob = _jobs.firstWhere(
      (job) => job.id == jobId,
      orElse: () => _jobs.first,
    );
    notifyListeners();
  }

  /// Fetch a single job from the backend and refresh selectedJob.
  /// Backend: GET /api/v1/jobs/{id}/
  ///
  /// NOTE: JobDetailAPIView has IsJobOwner permission which blocks labour
  /// users (403). selectJob() is the primary path from BrowseJobsScreen.
  /// fetchJobDetails() is available for direct deep-link scenarios once
  /// the backend permission is adjusted for GET requests.
  Future<void> fetchJobDetails(String jobId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _jobService.getJob(jobId);

      // APIResponse envelope: { success, message, data: { ...job fields } }
      final Map<String, dynamic> raw =
          response.data['data'] as Map<String, dynamic>;

      _selectedJob = JobModel.fromJson(raw);
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message']?.toString() ??
          'Failed to load job details. Check your connection.';
    } on Exception {
      _errorMessage = 'Something went wrong. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Apply for a job.
  /// Backend: POST /api/v1/jobs/{id}/apply/
  /// Returns true on success, false on failure.
  /// Sets _errorMessage on failure for callers that need the message.
  Future<bool> applyJob(String jobId) async {
    _isApplying = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _jobService.applyJob(jobId);

      // Mark the job as applied in the in-memory list so the UI
      // reflects the change immediately without a full refresh.
      final index = _jobs.indexWhere((job) => job.id == jobId);
      if (index != -1) {
        _jobs[index] = _jobs[index].copyWith(status: JobStatus.applied);
      }

      // Update selectedJob if it is the one being applied to.
      if (_selectedJob != null && _selectedJob!.id == jobId) {
        _selectedJob = _selectedJob!.copyWith(status: JobStatus.applied);
      }

      return true;
    } on DioException catch (e) {
      // Read the backend error message from the APIResponse envelope.
      _errorMessage = e.response?.data?['message']?.toString() ??
          _httpErrorMessage(e.response?.statusCode);
      return false;
    } on Exception {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isApplying = false;
      notifyListeners();
    }
  }

  /// Maps common HTTP status codes to user-friendly messages.
  String _httpErrorMessage(int? statusCode) {
    switch (statusCode) {
      case 401:
        return 'Your session has expired. Please log in again.';
      case 403:
        return 'You are not allowed to apply for this job.';
      case 404:
        return 'Job not found.';
      default:
        return 'Failed to apply. Check your connection.';
    }
  }

  Future<void> refreshJobs() async {
    await fetchJobs();
  }
}
