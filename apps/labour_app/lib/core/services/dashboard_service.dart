import 'package:dio/dio.dart';

import '../network/api_client.dart';
import '../network/api_constants.dart';
import 'storage_service.dart';

class DashboardService {
  final ApiClient _client = ApiClient();

  /// Fetch dashboard data for the authenticated labour user.
  /// Backend: GET /dashboard/
  ///
  /// Response shape:
  /// {
  ///   "stats": {
  ///     "active_jobs": int,
  ///     "completed_jobs": int,
  ///     "workers": int
  ///   },
  ///   "recent_jobs": [ ...JobSerializer fields... ],
  ///   "nearby_labour": [ ...LabourSerializer fields... ]
  /// }
  Future<Response> getDashboard() async {
    final token = await StorageService.getAccessToken();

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
