class ApiConstants {
  // Base URL
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000/api/v1/',
  );

  // =========================
  // Authentication
  // =========================
  static const String sendOtp = "auth/send-otp/";
  static const String verifyOtp = "auth/verify-otp/";
  static const String currentUser = "auth/me/";

  // =========================
  // Dashboard
  // =========================
  static const String dashboard = "dashboard/";

  // =========================
  // Jobs
  // =========================
  static const String jobs = "jobs/";

  // =========================
  // Farmer
  // =========================
  static const String farmerProfile = "farmer/profile/";

  // =========================
  // Labour
  // =========================
  static const String labourProfile = "labour/profile/";
  static const String labourSearch = "labour/search/";
  static const String nearbyLabour = "labour/nearby/";

  // =========================
  // Crop Market Intelligence
  // =========================
  static const String marketCrops = "market/crops/";
  static const String marketMandis = "market/mandis/";
  static const String marketLatestPrice = "market/prices/latest/";
  static const String marketHistoricalPrices = "market/prices/history/";
  static const String marketCompare = "market/compare/";
  static const String marketForecast = "market/forecast/";
}
