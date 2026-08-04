import '../features/dashboard/models/job_model.dart';

final List<JobModel> mockJobs = [
  JobModel(
    id: "1",
    title: "Wheat Harvesting",
    farmerName: "Suresh Patil",
    location: "Nashik",
    dailyWage: 550,
    durationDays: 3,
    description: "Harvest wheat crop.",
    status: JobStatus.available,
    requiredSkills: ["Harvesting"],
    workersNeeded: 4,
  ),

  JobModel(
    id: "2",
    title: "Sugarcane Cutting",
    farmerName: "Anil Patil",
    location: "Pune",
    dailyWage: 650,
    durationDays: 5,
    description: "Cut sugarcane.",
    status: JobStatus.applied,
    requiredSkills: ["Cutting"],
    workersNeeded: 10,
  ),

  JobModel(
    id: "3",
    title: "Cotton Picking",
    farmerName: "Ravi Shinde",
    location: "Ahmednagar",
    dailyWage: 500,
    durationDays: 4,
    description: "Pick cotton.",
    status: JobStatus.accepted,
    requiredSkills: ["Picking"],
    workersNeeded: 8,
  ),

  JobModel(
    id: "4",
    title: "Rice Plantation",
    farmerName: "Ganesh More",
    location: "Kolhapur",
    dailyWage: 700,
    durationDays: 7,
    description: "Rice plantation work.",
    status: JobStatus.completed,
    requiredSkills: ["Plantation"],
    workersNeeded: 12,
  ),
];