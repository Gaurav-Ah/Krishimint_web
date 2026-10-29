import 'package:dio/dio.dart';

import '../network/api_client.dart';
import '../network/api_constants.dart';
import 'storage_service.dart';

class JobService {
  final ApiClient _client = ApiClient();

  /// Fetch all jobs visible to the authenticated user.
  /// Backend: GET /jobs/
  ///
  /// NOTE: The backend currently filters jobs by created_by (farmer).
  /// A new endpoint GET /jobs/all/ (or a role-based filter) is required
  /// so labour users can browse all OPEN jobs. Until that backend change
  /// is made, this call will return an empty list for labour users.
  Future<Response> getJobs() async {
    final token = await StorageService.getAccessToken();

    return await _client.get(
      ApiConstants.jobsAll,
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );
  }

  /// Fetch a single job by ID.
  /// Backend: GET /jobs/{job_id}/
  Future<Response> getJob(String jobId) async {
    final token = await StorageService.getAccessToken();

    return await _client.get(
      "${ApiConstants.jobs}$jobId/",
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );
  }

  /// Apply for a job.
  /// Backend: POST /jobs/{job_id}/apply/
  Future<Response> applyJob(String jobId) async {
    final token = await StorageService.getAccessToken();

    return await _client.post(
      "${ApiConstants.jobs}$jobId/apply/",
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );
  }

  /// Fetch all applications for a specific job (farmer use — included for completeness).
  /// Backend: GET /jobs/{job_id}/applications/
  Future<Response> getJobApplications(String jobId) async {
    final token = await StorageService.getAccessToken();

    return await _client.get(
      "${ApiConstants.jobs}$jobId/applications/",
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );
  }
}
