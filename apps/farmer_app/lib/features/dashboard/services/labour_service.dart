import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/services/auth_service.dart';

class LabourService {
  final ApiClient _client = ApiClient();
  final AuthService _authService = AuthService();

  Future<Response> searchLabour({String query = ""}) async {
    final token = await _authService.getAccessToken();

    return await _client.get(
      ApiConstants.labourSearch,
      queryParameters: {
        "search": query,
      },
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );
  }
}