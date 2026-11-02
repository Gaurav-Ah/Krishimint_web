import 'package:dio/dio.dart';

import '../network/api_client.dart';
import '../network/api_constants.dart';
import 'storage_service.dart';

class AuthService {
  final ApiClient _client = ApiClient();

  /// Send OTP to the given phone number.
  /// Backend: POST /auth/send-otp/
  Future<Response> sendOtp({required String phone}) async {
    return await _client.post(
      ApiConstants.sendOtp,
      data: {
        "phone_number": phone,
      },
    );
  }

  /// Verify OTP and return JWT tokens.
  /// Backend: POST /auth/verify-otp/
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

  /// Persist the JWT pair from a successful verifyOtp response.
  Future<void> saveTokens({
    required String access,
    required String refresh,
  }) async {
    await StorageService.saveTokens(access: access, refresh: refresh);
  }

  /// Retrieve the stored access token (used by every authenticated service).
  Future<String?> getAccessToken() async {
    return await StorageService.getAccessToken();
  }

  /// Clear all stored tokens (logout).
  Future<void> logout() async {
    await StorageService.clearTokens();
  }
}
