import 'package:dio/dio.dart';

import '../network/api_client.dart';
import '../network/api_constants.dart';

class AuthService {
  final ApiClient _client = ApiClient();

  Future<Response> sendOtp({
    required String phone,
    required String role,
  }) async {
    return await _client.post(
      ApiConstants.register,
      data: {
        "phone_number": phone,
        "role": role,
      },
    );
  }

  Future<Response> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    return await _client.post(
      ApiConstants.verifyOtp,
      data: {
        "phone_number": phone,
        "otp": otp,
      },
    );
  }
}