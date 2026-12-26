// Firestore'daki users/{uid} belgesinin Dart karşılığı.
class UserProfile {
  UserProfile({
    required this.uid,
    required this.displayName,
    required this.department,
    required this.year,
    required List<String> interests,
    this.email = '',
    this.createdAt,
    this.updatedAt,
  }) : interests = List.unmodifiable(interests);

  // Belge kimliği UID olduğu için uid ayrıca alan olarak saklanmaz.
  // Eksik ya da yanlış türde alanlar uygulamayı çökertmez; boş değer alır ve
  // profil "eksik" sayılır.
  factory UserProfile.fromMap(String uid, Map<String, Object?> map) {
    final displayName = map['displayName'];
    final email = map['email'];
    final department = map['department'];
    final year = map['year'];
    final interests = map['interests'];
    final createdAt = map['createdAt'];
    final updatedAt = map['updatedAt'];

    return UserProfile(
      uid: uid,
      displayName: displayName is String ? displayName : '',
      email: email is String ? email : '',
      department: department is String ? department : '',
      year: year is int ? year : -1,
      interests: interests is List
          ? interests.whereType<String>().toList()
          : const [],
      createdAt: createdAt is DateTime ? createdAt.toUtc() : null,
      updatedAt: updatedAt is DateTime ? updatedAt.toUtc() : null,
    );
  }

  // İlk sürüm yalnızca DPÜ içindir; kullanıcı değiştiremez.
  static const universityName = 'Kütahya Dumlupınar Üniversitesi';

  // 0 hazırlık sınıfını gösterir.
  static const years = [0, 1, 2, 3, 4, 5, 6];

  static String yearName(int year) => year == 0 ? 'Hazırlık' : '$year. sınıf';

  final String uid;
  final String displayName;
  final String email;
  final String department;
  final int year;
  final List<String> interests;

  // Zamanları sunucu yazar; kaydedilmemiş bir profilde henüz yoktur.
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get university => universityName;

  bool get isComplete =>
      displayName.trim().length >= 2 &&
      department.trim().length >= 2 &&
      years.contains(year);

  Map<String, Object?> toMap() => {
    'displayName': displayName,
    'email': email,
    'university': university,
    'department': department,
    'year': year,
    'interests': interests,
    'createdAt': createdAt?.toUtc(),
    'updatedAt': updatedAt?.toUtc(),
  };
}
