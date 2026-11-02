

class WorkerRequestModel {
  final String id;
  final String jobId;
  final String jobTitle;
  final String farmerName;
  final String status;
  final DateTime createdAt;

  WorkerRequestModel({
    required this.id,
    required this.jobId,
    required this.jobTitle,
    required this.farmerName,
    required this.status,
    required this.createdAt,
  });

  factory WorkerRequestModel.fromJson(Map<String, dynamic> json) {
    return WorkerRequestModel(
      id: json['id']?.toString() ?? '',
      jobId: json['job']?.toString() ?? json['job_id']?.toString() ?? '',
      jobTitle: json['job_title']?.toString() ?? json['title']?.toString() ?? '',
      farmerName: json['farmer']?.toString() ?? json['farmer_name']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }
}
