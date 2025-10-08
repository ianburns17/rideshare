class User {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final bool isUbStudent;
  final bool ubVerified;
  final String? profilePhotoUrl;
  final double rating;
  final int completedTrips;
  final DateTime createdAt;
  final DateTime lastActive;
  final List<String> emergencyContacts;
  final String preferredLanguage; // 'en' or 'es'
  final UserPreferences preferences;

  User({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.isUbStudent = false,
    this.ubVerified = false,
    this.profilePhotoUrl,
    this.rating = 5.0,
    this.completedTrips = 0,
    required this.createdAt,
    required this.lastActive,
    this.emergencyContacts = const [],
    this.preferredLanguage = 'en',
    required this.preferences,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      email: json['email'],
      isUbStudent: json['is_ub_student'] ?? false,
      ubVerified: json['ub_verified'] ?? false,
      profilePhotoUrl: json['profile_photo_url'],
      rating: (json['rating'] ?? 5.0).toDouble(),
      completedTrips: json['completed_trips'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      lastActive: DateTime.parse(json['last_active']),
      emergencyContacts: List<String>.from(json['emergency_contacts'] ?? []),
      preferredLanguage: json['preferred_language'] ?? 'en',
      preferences: UserPreferences.fromJson(json['preferences'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'is_ub_student': isUbStudent,
      'ub_verified': ubVerified,
      'profile_photo_url': profilePhotoUrl,
      'rating': rating,
      'completed_trips': completedTrips,
      'created_at': createdAt.toIso8601String(),
      'last_active': lastActive.toIso8601String(),
      'emergency_contacts': emergencyContacts,
      'preferred_language': preferredLanguage,
      'preferences': preferences.toJson(),
    };
  }
}

class UserPreferences {
  final String? preferredGender; // 'male', 'female', 'any'
  final bool nonSmokerOnly;
  final bool ubCommunityOnly;
  final bool enableNotifications;
  final bool shareLocationDuringTrips;

  UserPreferences({
    this.preferredGender,
    this.nonSmokerOnly = false,
    this.ubCommunityOnly = false,
    this.enableNotifications = true,
    this.shareLocationDuringTrips = true,
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      preferredGender: json['preferred_gender'],
      nonSmokerOnly: json['non_smoker_only'] ?? false,
      ubCommunityOnly: json['ub_community_only'] ?? false,
      enableNotifications: json['enable_notifications'] ?? true,
      shareLocationDuringTrips: json['share_location_during_trips'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'preferred_gender': preferredGender,
      'non_smoker_only': nonSmokerOnly,
      'ub_community_only': ubCommunityOnly,
      'enable_notifications': enableNotifications,
      'share_location_during_trips': shareLocationDuringTrips,
    };
  }
}