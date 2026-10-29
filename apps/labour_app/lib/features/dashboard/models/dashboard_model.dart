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
    // Backend response shape:
    // {
    //   "stats": { "active_jobs": int, "completed_jobs": int, "workers": int },
    //   "recent_jobs": [...],
    //   "nearby_labour": [...]
    // }
    //
    // The backend dashboard is currently farmer-centric. Fields like
    // labourName, todayEarnings, nearbyJobsCount, rating, and
    // unreadNotificationsCount are not returned. Safe neutral defaults
    // are used — no values are fabricated from unrelated fields.
    return const DashboardModel(
      // Not returned by backend yet.
      labourName: '',

      profilePhotoUrl: null,

      // Not returned by backend yet.
      todayEarnings: 0,

      // Not returned by backend yet — do not proxy from active_jobs.
      nearbyJobsCount: 0,

      // Not returned by backend yet.
      hasActiveJob: false,

      activeJobTitle: null,
      activeJobId: null,

      // Not returned by backend yet.
      unreadNotificationsCount: 0,

      // Not returned by backend yet.
      rating: 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'labour_name': labourName,
      'profile_photo': profilePhotoUrl,
      'today_earnings': todayEarnings,
      'nearby_jobs_count': nearbyJobsCount,
      'has_active_job': hasActiveJob,
      'active_job_title': activeJobTitle,
      'active_job_id': activeJobId,
      'unread_notifications': unreadNotificationsCount,
      'rating': rating,
    };
  }
}