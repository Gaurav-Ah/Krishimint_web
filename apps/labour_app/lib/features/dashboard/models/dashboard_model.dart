class DashboardModel {
  final String labourName;
  final String? profilePhotoUrl;
  final double todayEarnings;
  final int nearbyJobsCount;
  final bool hasActiveJob;
  final String? activeJobTitle;
  final String? activeJobId;
  final int unreadNotificationsCount;
  final double rating;

  const DashboardModel({
    required this.labourName,
    this.profilePhotoUrl,
    required this.todayEarnings,
    required this.nearbyJobsCount,
    required this.hasActiveJob,
    this.activeJobTitle,
    this.activeJobId,
    required this.unreadNotificationsCount,
    required this.rating,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      labourName: json['labourName'] ?? '',
      profilePhotoUrl: json['profilePhotoUrl'],
      todayEarnings: (json['todayEarnings'] ?? 0).toDouble(),
      nearbyJobsCount: json['nearbyJobsCount'] ?? 0,
      hasActiveJob: json['hasActiveJob'] ?? false,
      activeJobTitle: json['activeJobTitle'],
      activeJobId: json['activeJobId'],
      unreadNotificationsCount: json['unreadNotificationsCount'] ?? 0,
      rating: (json['rating'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'labourName': labourName,
      'profilePhotoUrl': profilePhotoUrl,
      'todayEarnings': todayEarnings,
      'nearbyJobsCount': nearbyJobsCount,
      'hasActiveJob': hasActiveJob,
      'activeJobTitle': activeJobTitle,
      'activeJobId': activeJobId,
      'unreadNotificationsCount': unreadNotificationsCount,
      'rating': rating,
    };
  }
}