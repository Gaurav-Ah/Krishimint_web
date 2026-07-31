import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/services/auth_service.dart';

class DashboardService {
  final ApiClient _client = ApiClient();
  final AuthService _authService = AuthService();

  Future<Response> getDashboard() async {
    final token = await _authService.getAccessToken();

    return await _client.get(
      ApiConstants.dashboard,
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );
  }
}