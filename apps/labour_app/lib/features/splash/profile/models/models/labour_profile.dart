/// Model representing a labourer's full profile details.
///
/// Used across Edit Profile, Skills, Experience, and Availability
/// screens.
class LabourProfile {
  const LabourProfile({
    required this.id,
    required this.name,
    required this.phone,
    this.photoUrl,
    required this.skills,
    required this.experienceYears,
    required this.dailyWage,
    required this.isAvailable,
    required this.rating,
    this.bio,
    this.location,
  });

  final String id;
  final String name;
  final String phone;
  final String? photoUrl;
  final List<String> skills;
  final int experienceYears;
  final double dailyWage;
  final bool isAvailable;
  final double rating;
  final String? bio;
  final String? location;

  factory LabourProfile.fromJson(Map<String, dynamic> json) {
    return LabourProfile(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      photoUrl: json['photoUrl'],
      skills: (json['skills'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      experienceYears: json['experienceYears'] ?? 0,
      dailyWage: (json['dailyWage'] ?? 0).toDouble(),
      isAvailable: json['isAvailable'] ?? true,
      rating: (json['rating'] ?? 0).toDouble(),
      bio: json['bio'],
      location: json['location'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'photoUrl': photoUrl,
      'skills': skills,
      'experienceYears': experienceYears,
      'dailyWage': dailyWage,
      'isAvailable': isAvailable,
      'rating': rating,
      'bio': bio,
      'location': location,
    };
  }

  LabourProfile copyWith({
    String? id,
    String? name,
    String? phone,
    String? photoUrl,
    List<String>? skills,
    int? experienceYears,
    double? dailyWage,
    bool? isAvailable,
    double? rating,
    String? bio,
    String? location,
  }) {
    return LabourProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      skills: skills ?? this.skills,
      experienceYears: experienceYears ?? this.experienceYears,
      dailyWage: dailyWage ?? this.dailyWage,
      isAvailable: isAvailable ?? this.isAvailable,
      rating: rating ?? this.rating,
      bio: bio ?? this.bio,
      location: location ?? this.location,
    );
  }
}