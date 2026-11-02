import '../widgets/recent_job_card.dart';
class JobModel {
  final String id;
  final String? jobImage;
  final String title;
  final String description;
  final String category;
  final String location;
  final String salary;
  final int workersRequired;
  final int workersHired;
  final String startDate;
  final String endDate;
  final String status;
  final String createdAt;
  final String updatedAt;
  final int createdBy;
  final double? latitude;
  final double? longitude;

  JobModel({
    required this.id,
    this.jobImage,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    this.latitude,
    this.longitude,
    required this.salary,
    required this.workersRequired,
    required this.workersHired,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      id: json["id"]?.toString() ?? "",
      jobImage: json["job_image"]?.toString(),
      title: json["title"]?.toString() ?? "",
      description: json["description"]?.toString() ?? "",
      category: json["category"]?.toString() ?? "",
      location: json["location"]?.toString() ?? "",
      latitude: json["latitude"] == null
          ? null
          : (json["latitude"] is num
              ? (json["latitude"] as num).toDouble()
              : double.tryParse(json["latitude"].toString())),
      longitude: json["longitude"] == null
          ? null
          : (json["longitude"] is num
              ? (json["longitude"] as num).toDouble()
              : double.tryParse(json["longitude"].toString())),
      salary: json["salary"]?.toString() ?? "0",
      workersRequired: json["workers_required"] is int
          ? json["workers_required"]
          : (int.tryParse(json["workers_required"]?.toString() ?? "") ?? 1),
      workersHired: json["workers_hired"] is int
          ? json["workers_hired"]
          : (int.tryParse(json["workers_hired"]?.toString() ?? "") ?? 0),
      startDate: json["start_date"]?.toString() ?? "",
      endDate: json["end_date"]?.toString() ?? "",
      status: json["status"]?.toString() ?? "OPEN",
      createdAt: json["created_at"]?.toString() ?? "",
      updatedAt: json["updated_at"]?.toString() ?? "",
      createdBy: json["created_by"] is int
          ? json["created_by"]
          : (int.tryParse(json["created_by"]?.toString() ?? "") ?? 0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "job_image": jobImage,
      "title": title,
      "description": description,
      "category": category,
      "location": location,
      "latitude": latitude,
      "longitude": longitude,
      "salary": salary,
      "workers_required": workersRequired,
      "workers_hired": workersHired,
      "start_date": startDate,
      "end_date": endDate,
      "status": status,
      "created_at": createdAt,
      "updated_at": updatedAt,
      "created_by": createdBy,
    };
  }
  JobStatus get jobStatus {
    switch (status.toUpperCase()) {
      case "OPEN":
        return JobStatus.open;

      case "COMPLETED":
        return JobStatus.completed;

      case "CANCELLED":
        return JobStatus.cancelled;

      default:
        return JobStatus.open;
    }
  }
}