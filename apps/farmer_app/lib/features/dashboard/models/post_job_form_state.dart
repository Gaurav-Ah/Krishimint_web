import '../models/job_model.dart';

/// Central form state for the Post Job experience.
/// Designed cleanly so it easily serializes to backend payloads
/// and can be prefilled by voice / n8n or an existing JobModel during Edit.
class PostJobFormState {
  String title;
  String description;
  String category;
  String location;
  double? latitude;
  double? longitude;
  DateTime startDate;
  DateTime endDate;
  int workersRequired;
  int salary;

  PostJobFormState({
    this.title = '',
    this.description = '',
    this.category = 'Harvesting',
    this.location = 'Nashik, Maharashtra',
    this.latitude = 19.9975,
    this.longitude = 73.7898,
    DateTime? startDate,
    DateTime? endDate,
    this.workersRequired = 4,
    this.salary = 500,
  })  : startDate = startDate ?? DateTime.now(),
        endDate = endDate ?? DateTime.now().add(const Duration(days: 2));

  factory PostJobFormState.fromJobModel(JobModel job) {
    DateTime start = DateTime.now();
    DateTime end = DateTime.now().add(const Duration(days: 2));
    try {
      start = DateTime.parse(job.startDate);
    } catch (_) {}
    try {
      end = DateTime.parse(job.endDate);
    } catch (_) {}

    int wage = 500;
    try {
      wage = double.parse(job.salary).toInt();
    } catch (_) {}

    return PostJobFormState(
      title: job.title,
      description: job.description,
      category: job.category.isNotEmpty ? job.category : 'Harvesting',
      location: job.location.isNotEmpty ? job.location : 'Nashik, Maharashtra',
      latitude: job.latitude ?? 19.9975,
      longitude: job.longitude ?? 73.7898,
      startDate: start,
      endDate: end,
      workersRequired: job.workersRequired > 0 ? job.workersRequired : 1,
      salary: wage > 0 ? wage : 500,
    );
  }

  factory PostJobFormState.fromJson(Map<String, dynamic> json) {
    DateTime start = DateTime.now();
    DateTime end = DateTime.now().add(const Duration(days: 2));
    if (json['start_date'] != null) {
      try {
        start = DateTime.parse(json['start_date']);
      } catch (_) {}
    }
    if (json['end_date'] != null) {
      try {
        end = DateTime.parse(json['end_date']);
      } catch (_) {}
    }

    return PostJobFormState(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? 'Harvesting',
      location: json['location'] ?? 'Nashik, Maharashtra',
      latitude: json['latitude']?.toDouble() ?? 19.9975,
      longitude: json['longitude']?.toDouble() ?? 73.7898,
      startDate: start,
      endDate: end,
      workersRequired: json['workers_required'] ?? 4,
      salary: json['salary'] is int
          ? json['salary']
          : (int.tryParse(json['salary']?.toString() ?? '') ?? 500),
    );
  }

  Map<String, dynamic> toBackendPayload() {
    return {
      "title": title.trim(),
      "description": description.trim(),
      "category": category,
      "location": location.trim(),
      "latitude": latitude,
      "longitude": longitude,
      "salary": salary,
      "workers_required": workersRequired,
      "start_date": startDate.toIso8601String().split("T")[0],
      "end_date": endDate.toIso8601String().split("T")[0],
    };
  }

  PostJobFormState copyWith({
    String? title,
    String? description,
    String? category,
    String? location,
    double? latitude,
    double? longitude,
    DateTime? startDate,
    DateTime? endDate,
    int? workersRequired,
    int? salary,
  }) {
    return PostJobFormState(
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      workersRequired: workersRequired ?? this.workersRequired,
      salary: salary ?? this.salary,
    );
  }
}
