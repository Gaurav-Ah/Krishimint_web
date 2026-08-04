class ApiConstants {
  ApiConstants._();

  static const String baseUrl = "http://localhost:8000/api";

  // Auth
  static const String login = "/auth/login/";
  static const String verifyOtp = "/auth/verify-otp/";

  // Jobs
  static const String jobs = "/jobs/";
  static const String applyJob = "/jobs/apply/";

  // Add these three
  static const String appliedJobs = "/jobs/applied/";
  static const String acceptedJobs = "/jobs/accepted/";
  static const String completedJobs = "/jobs/completed/";

  // Dashboard
  static const String dashboard = "/dashboard/";

  // Profile
  static const String profile = "/labour/profile/";

  // Notifications
  static const String notifications = "/notifications/";

  // Chat
  static const String chats = "/chat/";

  // Earnings
  static const String earnings = "/payments/";
}