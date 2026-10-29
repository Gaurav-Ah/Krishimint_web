import 'package:dio/dio.dart';

import '../network/api_client.dart';
import '../network/api_constants.dart';
import 'storage_service.dart';

class NotificationService {
  final ApiClient _client = ApiClient();

  /// Fetch all notifications for the authenticated user.
  /// Backend: GET /notifications/
  ///
  /// Response fields (from Notification model):
  ///   id (UUID), user (FK), title, message, is_read (bool), created_at
  Future<Response> getNotifications() async {
    final token = await StorageService.getAccessToken();

    return await _client.get(
      ApiConstants.notifications,
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );
  }
}
