/// Status of a job from the labourer's perspective.
enum JobStatus {
  available,
  applied,
  accepted,
  completed,
  rejected;

  /// Maps both backend Job.status values (OPEN, IN_PROGRESS, COMPLETED,
  /// CANCELLED) and backend ApplicationStatus values (PENDING, ACCEPTED,
  /// REJECTED) to the labour app's perspective enum.
  static JobStatus fromString(String value) {
    switch (value.toUpperCase()) {
      // Backend Job.status values
      case 'OPEN':
        return JobStatus.available;
      case 'IN_PROGRESS':
        return JobStatus.accepted;
      case 'COMPLETED':
        return JobStatus.completed;
      case 'CANCELLED':
        return JobStatus.rejected;
      // Backend ApplicationStatus values
      case 'PENDING':
        return JobStatus.applied;
      case 'ACCEPTED':
        return JobStatus.accepted;
      case 'REJECTED':
        return JobStatus.rejected;
      default:
        return JobStatus.available;
    }
  }
}

/// Model representing a single job listing within the Labour App.
class JobModel {
  const JobModel({
    required this.id,
    required this.title,
    required this.farmerName,
    required this.location,
    required this.dailyWage,
    required this.durationDays,
    required this.description,
    this.isActive = false,
    this.status = JobStatus.available,
    this.farmerPhotoUrl,
    this.farmerPhone,
    this.distanceKm = 0,
    this.postedAt,
    this.requiredSkills = const [],
    this.workersNeeded = 1,
  });

  final String id;
  final String title;
  final String farmerName;
  final String location;
  final double dailyWage;
  final int durationDays;
  final String description;
  final bool isActive;
  final JobStatus status;
  final String? farmerPhotoUrl;
  final String? farmerPhone;
  final double distanceKm;
  final DateTime? postedAt;
  final List<String> requiredSkills;
  final int workersNeeded;

  factory JobModel.fromJson(Map<String, dynamic> json) {
    // Derive duration from start_date + end_date when present.
    // Falls back to a direct durationDays field for any future endpoints.
    int duration = 1;
    if (json['start_date'] != null && json['end_date'] != null) {
      final start = DateTime.tryParse(json['start_date'].toString());
      final end = DateTime.tryParse(json['end_date'].toString());
      if (start != null && end != null) {
        duration = end.difference(start).inDays;
        if (duration < 1) duration = 1;
      }
    } else {
      duration = json['durationDays'] is int
          ? json['durationDays']
          : int.tryParse(json['duration']?.toString() ?? '') ?? 1;
    }

    // Backend status values: OPEN, IN_PROGRESS, COMPLETED, CANCELLED.
    final String rawStatus = (json['status'] ?? 'OPEN').toString();
    final JobStatus jobStatus = JobStatus.fromString(rawStatus);

    // isActive: true when the job is OPEN on the backend.
    final bool active = rawStatus.toUpperCase() == 'OPEN';

    return JobModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',

      // Backend SerializerMethodField added in Phase 5 backend fix.
      farmerName: json['farmer_name']?.toString() ?? '',

      location: json['location']?.toString() ?? '',

      // Backend field is 'salary', not 'dailyWage' or 'wage'.
      dailyWage: double.tryParse(
            (json['salary'] ?? json['daily_wage'] ?? json['dailyWage'] ?? 0)
                .toString(),
          ) ??
          0.0,

      durationDays: duration,
      description: json['description']?.toString() ?? '',
      isActive: active,
      status: jobStatus,

      // Backend field is 'job_image'.
      farmerPhotoUrl: json['job_image']?.toString(),

      // Backend SerializerMethodField added in Phase 5 backend fix.
      farmerPhone: json['farmer_phone']?.toString(),

      // Only present in the nearby-labour endpoint response.
      distanceKm: double.tryParse(
            (json['distanceKm'] ?? json['distance'] ?? 0).toString(),
          ) ??
          0.0,

      // Backend uses 'created_at', not 'postedAt'.
      postedAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,

      // Backend has no requiredSkills field — always empty list.
      requiredSkills: const [],

      // Backend field is 'workers_required'.
      workersNeeded: json['workers_required'] is int
          ? json['workers_required']
          : int.tryParse(
                (json['workers_required'] ?? json['workersNeeded'] ?? 1)
                    .toString(),
              ) ??
              1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'location': location,
      'salary': dailyWage,
      'workers_required': workersNeeded,
      'description': description,
      'status': status.name,
      'job_image': farmerPhotoUrl,
      'created_at': postedAt?.toIso8601String(),
    };
  }

  JobModel copyWith({
    String? id,
    String? title,
    String? farmerName,
    String? location,
    double? dailyWage,
    int? durationDays,
    String? description,
    bool? isActive,
    JobStatus? status,
    String? farmerPhotoUrl,
    String? farmerPhone,
    double? distanceKm,
    DateTime? postedAt,
    List<String>? requiredSkills,
    int? workersNeeded,
  }) {
    return JobModel(
      id: id ?? this.id,
      title: title ?? this.title,
      farmerName: farmerName ?? this.farmerName,
      location: location ?? this.location,
      dailyWage: dailyWage ?? this.dailyWage,
      durationDays: durationDays ?? this.durationDays,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      status: status ?? this.status,
      farmerPhotoUrl: farmerPhotoUrl ?? this.farmerPhotoUrl,
      farmerPhone: farmerPhone ?? this.farmerPhone,
      distanceKm: distanceKm ?? this.distanceKm,
      postedAt: postedAt ?? this.postedAt,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      workersNeeded: workersNeeded ?? this.workersNeeded,
    );
  }
}