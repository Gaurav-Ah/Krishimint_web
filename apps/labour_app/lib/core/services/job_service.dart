import 'package:dio/dio.dart';

import '../../features/dashboard/models/job_model.dart';
import '../network/api_client.dart';
import '../network/api_constants.dart';

class JobService {
  JobService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// Fetch all available jobs
  Future<List<JobModel>> getJobs() async {
    try {
      final Response response = await _apiClient.get(
        ApiConstants.jobs,
      );

      final List<dynamic> data = response.data as List<dynamic>;

      return data
          .map((job) => JobModel.fromJson(job as Map<String, dynamic>))
          .toList();
    } on DioException {
      rethrow;
    } catch (_) {
      throw Exception('Failed to fetch jobs');
    }
  }

  /// Fetch a single job
  Future<JobModel> getJobDetails(String jobId) async {
    try {
      final Response response = await _apiClient.get(
        '${ApiConstants.jobs}/$jobId/',
      );

      return JobModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException {
      rethrow;
    } catch (_) {
      throw Exception('Failed to fetch job details');
    }
  }

  /// Apply for a job
  Future<void> applyJob(String jobId) async {
    try {
      await _apiClient.post(
        '${ApiConstants.jobs}/$jobId/apply/',
      );
    } on DioException {
      rethrow;
    } catch (_) {
      throw Exception('Failed to apply for job');
    }
  }

  /// Jobs applied by labour
  Future<List<JobModel>> getAppliedJobs() async {
    try {
      final Response response = await _apiClient.get(
        ApiConstants.appliedJobs,
      );

      final List<dynamic> data = response.data as List<dynamic>;

      return data
          .map((job) => JobModel.fromJson(job as Map<String, dynamic>))
          .toList();
    } on DioException {
      rethrow;
    } catch (_) {
      throw Exception('Failed to fetch applied jobs');
    }
  }

  /// Accepted jobs
  Future<List<JobModel>> getAcceptedJobs() async {
    try {
      final Response response = await _apiClient.get(
        ApiConstants.acceptedJobs,
      );

      final List<dynamic> data = response.data as List<dynamic>;

      return data
          .map((job) => JobModel.fromJson(job as Map<String, dynamic>))
          .toList();
    } on DioException {
      rethrow;
    } catch (_) {
      throw Exception('Failed to fetch accepted jobs');
    }
  }

  /// Completed jobs
  Future<List<JobModel>> getCompletedJobs() async {
    try {
      final Response response = await _apiClient.get(
        ApiConstants.completedJobs,
      );

      final List<dynamic> data = response.data as List<dynamic>;

      return data
          .map((job) => JobModel.fromJson(job as Map<String, dynamic>))
          .toList();
    } on DioException {
      rethrow;
    } catch (_) {
      throw Exception('Failed to fetch completed jobs');
    }
  }
}