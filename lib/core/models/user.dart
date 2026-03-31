class User {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final String university;
  final List<String> courses;
  final List<String> interests;
  final List<String> collaborationPreferences;
  final DateTime createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    required this.university,
    required this.courses,
    required this.interests,
    required this.collaborationPreferences,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      photoUrl: json['photoUrl'] as String?,
      university: json['university'] as String? ?? '',
      courses: (json['courses'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      interests: (json['interests'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      collaborationPreferences:
          (json['collaborationPreferences'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              [],
      createdAt: _parseDateTime(json['createdAt']),
    );
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) return DateTime.parse(value);
    // Handle Firestore Timestamp
    if (value.runtimeType.toString() == 'Timestamp') {
      return (value as dynamic).toDate();
    }
    return DateTime.now();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'university': university,
      'courses': courses,
      'interests': interests,
      'collaborationPreferences': collaborationPreferences,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
