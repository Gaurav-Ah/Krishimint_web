class ApiConstants {
  // Base URL
  static const String baseUrl = "http://127.0.0.1:8000/api/v1";

  // =========================
  // Authentication
  // =========================
  static const String sendOtp = "/auth/send-otp/";
  static const String verifyOtp = "/auth/verify-otp/";
  static const String currentUser = "/auth/me/";

  // =========================
  // Dashboard
  // =========================
  static const String dashboard = "/dashboard/";

  // =========================
  // Jobs
  // =========================
  static const String jobs = "/jobs/";

  // =========================
  // Farmer
  // =========================
  static const String farmerProfile = "/farmer/profile/";

  // =========================
  // Labour
  // =========================
  static const String labourProfile = "/labour/profile/";
  static const String labourSearch = "/labour/search/";
  static const String nearbyLabour = "/labour/nearby/";
}