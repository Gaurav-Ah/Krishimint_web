import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../network/api_client.dart';
import '../network/api_constants.dart';

class AuthService {
  final ApiClient _client = ApiClient();
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  Future<Response> sendOtp({
    required String phone,
  }) async {
    return await _client.post(
      ApiConstants.sendOtp,
      data: {
        "phone_number": phone,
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
  Future<void> saveTokens({
    required String access,
    required String refresh,
  }) async {
    await _storage.write(
      key: "access_token",
      value: access,
  );

  await _storage.write(
    key: "refresh_token",
    value: refresh,
  );
  }

  Future<String?> getAccessToken() async {
    return await _storage.read(
      key: "access_token",
    );
  }

  Future<void> logout() async {
    await _storage.deleteAll();
  }
}