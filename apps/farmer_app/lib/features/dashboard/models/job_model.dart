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
      id: json["id"],
      jobImage: json["job_image"],
      title: json["title"],
      description: json["description"],
      category: json["category"],
      location: json["location"] ?? "",
      latitude: json["latitude"]?.toDouble(),
      longitude: json["longitude"]?.toDouble(),
      salary: json["salary"].toString(),
      workersRequired: json["workers_required"],
      workersHired: json["workers_hired"],
      startDate: json["start_date"],
      endDate: json["end_date"],
      status: json["status"],
      createdAt: json["created_at"],
      updatedAt: json["updated_at"],
      createdBy: json["created_by"],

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