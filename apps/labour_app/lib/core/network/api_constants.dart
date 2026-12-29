class ApiConstants {
  ApiConstants._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000/api/v1/',
  );

  static const String incomingRequests = "jobs/incoming-requests/";

  // Auth
  static const String sendOtp = "auth/send-otp/";
  static const String verifyOtp = "auth/verify-otp/";
  static const String tokenRefresh = "auth/refresh/";
  static const String me = "auth/me/";

  // Jobs
  static const String jobs = "jobs/";
  static const String jobsAll = "jobs/all/";

  // Labour profile & location
  static const String labourProfile = "labour/profile/";
  static const String labourLocation = "labour/location/";

  // Dashboard
  static const String dashboard = "dashboard/";

  // Notifications
  static const String notifications = "notifications/";
}
