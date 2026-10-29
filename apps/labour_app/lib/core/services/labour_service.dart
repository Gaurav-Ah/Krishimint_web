import 'package:dio/dio.dart';

import '../network/api_client.dart';
import '../network/api_constants.dart';
import 'storage_service.dart';

class LabourService {
  final ApiClient _client = ApiClient();

  /// Fetch the authenticated labour user's profile.
  /// Backend: GET /labour/profile/
  ///
  /// Response fields (from Labour model):
  ///   id, user, full_name, age, experience, daily_wage, skills (plain text),
  ///   available, is_online, rating, total_jobs, latitude, longitude,
  ///   profile_image, created_at, updated_at
  Future<Response> getProfile() async {
    final token = await StorageService.getAccessToken();

    return await _client.get(
      ApiConstants.labourProfile,
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );
  }

  /// Create the labour profile (called once after first login).
  /// Backend: POST /labour/profile/
  ///
  /// Required body fields: full_name, age, experience, daily_wage, skills
  Future<Response> createProfile(Map<String, dynamic> data) async {
    final token = await StorageService.getAccessToken();

    return await _client.post(
      ApiConstants.labourProfile,
      data: data,
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );
  }

  /// Update the labour profile.
  /// Backend: PUT /labour/profile/
  ///
  /// Accepts partial updates — only send fields that changed.
  /// Note: skills must be sent as a comma-separated plain text string,
  ///       e.g. "Harvesting,Irrigation,Sowing" — the backend stores it as TextField.
  Future<Response> updateProfile(Map<String, dynamic> data) async {
    final token = await StorageService.getAccessToken();

    return await _client.put(
      ApiConstants.labourProfile,
      data: data,
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );
  }

  /// Update the labour user's GPS location and online status.
  /// Backend: POST /labour/location/
  ///
  /// Required body fields: latitude (Decimal), longitude (Decimal), is_online (bool)
  Future<Response> updateLocation({
    required double latitude,
    required double longitude,
    required bool isOnline,
  }) async {
    final token = await StorageService.getAccessToken();

    return await _client.post(
      ApiConstants.labourLocation,
      data: {
        "latitude": latitude,
        "longitude": longitude,
        "is_online": isOnline,
      },
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );
  }
}
