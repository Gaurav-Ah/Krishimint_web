class ApiConstants {
  ApiConstants._();

  static const String incomingRequests = "jobs/incoming-requests/";
  static const String baseUrl = "http://127.0.0.1:8000/api/v1/";

  // Auth
  static const String sendOtp = "auth/send-otp/";
  static const String verifyOtp = "auth/verify-otp/";
  static const String me = "auth/me/";

  // Jobs
  static const String jobs = "jobs/";
  static const String jobsAll = "jobs/all/"; // endpoint for labour to get all open jobs

  // Labour profile & location
  static const String labourProfile = "labour/profile/";
  static const String labourLocation = "labour/location/";

  // Dashboard
  static const String dashboard = "dashboard/";

  // Notifications
  static const String notifications = "notifications/";
}