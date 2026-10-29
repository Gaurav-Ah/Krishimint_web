import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/services/auth_service.dart';

class WorkerRequestService {
  final ApiClient _client = ApiClient();
  final AuthService _authService = AuthService();

  Future<Response> getIncomingRequests() async {
    final token = await _authService.getAccessToken();
    return await _client.get(
      ApiConstants.incomingRequests,
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
  }

  Future<Response> acceptRequest(String requestId) async {
    final token = await _authService.getAccessToken();
    return await _client.post(
      '/jobs/requests/$requestId/accept/',
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
  }

  Future<Response> declineRequest(String requestId) async {
    final token = await _authService.getAccessToken();
    return await _client.post(
      '/jobs/requests/$requestId/decline/',
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
  }
}
