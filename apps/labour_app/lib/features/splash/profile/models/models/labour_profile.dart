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
    // Backend Labour serializer (fields = "__all__") returns:
    //   id, user (FK UUID), full_name, age, experience, daily_wage,
    //   skills (plain comma-separated text), available, is_online,
    //   rating, total_jobs, latitude, longitude,
    //   profile_image, profile_photo, created_at, updated_at
    //
    // Note: phone_number lives on the User model, not Labour.
    // The serializer returns user as a UUID FK only — phone defaults to ''.

    // skills is stored as plain comma-separated text on the backend.
    // Split it into a List<String>, trimming whitespace from each entry.
    final List<String> skillsList = (() {
      final raw = json['skills'];
      if (raw == null || raw.toString().trim().isEmpty) return <String>[];
      return raw
          .toString()
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    })();

    return LabourProfile(
      id: json['id']?.toString() ?? '',

      // Backend field is 'full_name'.
      name: json['full_name']?.toString() ?? '',

      // Backend does not return phone_number on the Labour serializer.
      // Populated separately from /auth/me/ when needed.
      phone: json['phone_number']?.toString() ?? '',

      // Backend has two image fields: profile_image and profile_photo.
      // Prefer profile_photo; fall back to profile_image.
      photoUrl: (json['profile_photo'] ?? json['profile_image'])?.toString(),

      skills: skillsList,

      // Backend field is 'experience' (int years).
      experienceYears: json['experience'] is int
          ? json['experience']
          : int.tryParse(
                (json['experience'] ?? json['experienceYears'] ?? 0)
                    .toString(),
              ) ??
              0,

      // Backend field is 'daily_wage'.
      dailyWage: double.tryParse(
            (json['daily_wage'] ?? json['dailyWage'] ?? 0).toString(),
          ) ??
          0.0,

      // Backend field is 'available'.
      isAvailable: json['available'] as bool? ?? true,

      rating: double.tryParse(json['rating']?.toString() ?? '0') ?? 0.0,

      // Backend has no bio field — always null.
      bio: null,

      // Backend has no location text field — always null.
      location: null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'full_name': name,
      // skills is stored as plain comma-separated text on the backend.
      'skills': skills.join(', '),
      'experience': experienceYears,
      'daily_wage': dailyWage,
      'available': isAvailable,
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