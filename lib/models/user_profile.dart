class UserProfile {
  UserProfile({
    required this.uid,
    required this.displayName,
    required this.department,
    required this.year,
    required List<String> interests,
    required this.createdAt,
  }) : interests = List.unmodifiable(interests);

  factory UserProfile.fromMap(String uid, Map<String, Object?> map) {
    return UserProfile(
      uid: uid,
      displayName: map['displayName'] as String,
      department: map['department'] as String,
      year: map['year'] as int,
      interests: List<String>.from(map['interests'] as List),
      createdAt: (map['createdAt'] as DateTime).toUtc(),
    );
  }

  final String uid;
  final String displayName;
  final String department;
  final int year;
  final List<String> interests;
  final DateTime createdAt;

  Map<String, Object?> toMap() => {
    'displayName': displayName,
    'department': department,
    'year': year,
    'interests': interests,
    'createdAt': createdAt.toUtc(),
  };
}
