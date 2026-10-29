import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/services/auth_service.dart';

class JobService {
  final ApiClient _client = ApiClient();
  final AuthService _authService = AuthService();
  Future<Response> createJob(Map<String, dynamic> data) async {
    final token = await _authService.getAccessToken();

    return await _client.post(
      ApiConstants.jobs,
      data: data,
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );
  }
  Future<Response> getJobs() async {
    final token = await _authService.getAccessToken();

    return await _client.get(
      ApiConstants.jobs,
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );
  }
  Future<Response> getJob(String jobId) async {
    final token = await _authService.getAccessToken();

    return await _client.get(
      "${ApiConstants.jobs}$jobId/",
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );
  }

  Future<Response> updateJob(
    String jobId,
    Map<String, dynamic> data,
  ) async {
    final token = await _authService.getAccessToken();

    return await _client.put(
      "${ApiConstants.jobs}$jobId/",
      data: data,
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );
  }


  /// Fetch nearby workers for a job with optional radius (in km).
  Future<Response> getNearbyWorkers(String jobId, {int radius = 5}) async {
    final token = await _authService.getAccessToken();
    return await _client.get(
      "${ApiConstants.jobs}$jobId/nearby-workers/",
      queryParameters: {"radius": radius.toString()},
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
  }

  /// Request a specific labourer for a job.
  Future<Response> requestWorker(String jobId, String labourerId) async {
    final token = await _authService.getAccessToken();
    return await _client.post(
      "${ApiConstants.jobs}$jobId/request-worker/",
      data: {
        "labour": labourerId,
        "labourer_id": labourerId,
      },
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
  }

  Future<Response> deleteJob(String jobId) async {
    final token = await _authService.getAccessToken();

    return await _client.delete(
      "${ApiConstants.jobs}$jobId/",
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );
  }
}
