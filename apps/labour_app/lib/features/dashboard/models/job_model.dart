/// Status of a job from the labourer's perspective.
enum JobStatus {
  available,
  applied,
  accepted,
  completed,
  rejected;

  static JobStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'applied':
        return JobStatus.applied;
      case 'accepted':
        return JobStatus.accepted;
      case 'completed':
        return JobStatus.completed;
      case 'rejected':
        return JobStatus.rejected;
      case 'available':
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
  final double distanceKm;
  final DateTime? postedAt;
  final List<String> requiredSkills;
  final int workersNeeded;

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      farmerName: json['farmerName'] ?? '',
      location: json['location'] ?? '',
      dailyWage: (json['dailyWage'] ?? json['wage'] ?? 0).toDouble(),
      durationDays: json['durationDays'] is int
          ? json['durationDays']
          : int.tryParse(json['duration']?.toString() ?? '') ?? 1,
      description: json['description'] ?? '',
      isActive: json['isActive'] ?? false,
      status: JobStatus.fromString(json['status'] ?? 'available'),
      farmerPhotoUrl: json['farmerPhotoUrl'],
      distanceKm: (json['distanceKm'] ?? 0).toDouble(),
      postedAt: json['postedAt'] != null
          ? DateTime.tryParse(json['postedAt'])
          : null,
      requiredSkills: (json['requiredSkills'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      workersNeeded: json['workersNeeded'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'farmerName': farmerName,
      'location': location,
      'dailyWage': dailyWage,
      'durationDays': durationDays,
      'description': description,
      'isActive': isActive,
      'status': status.name,
      'farmerPhotoUrl': farmerPhotoUrl,
      'distanceKm': distanceKm,
      'postedAt': postedAt?.toIso8601String(),
      'requiredSkills': requiredSkills,
      'workersNeeded': workersNeeded,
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
      distanceKm: distanceKm ?? this.distanceKm,
      postedAt: postedAt ?? this.postedAt,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      workersNeeded: workersNeeded ?? this.workersNeeded,
    );
  }
}