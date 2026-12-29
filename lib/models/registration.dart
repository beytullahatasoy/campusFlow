enum Attendance {
  unmarked('Yoklama alınmadı'),
  present('Katıldı'),
  absent('Katılmadı');

  const Attendance(this.label);
  final String label;
}

// Bir öğrencinin bir etkinliğe kaydı.
class Registration {
  const Registration({
    required this.eventId,
    required this.clubId,
    required this.userId,
    required this.displayName,
    this.attendance = Attendance.unmarked,
    this.createdAt,
  });

  factory Registration.fromMap(Map<String, Object?> map) => Registration(
    eventId: map['eventId'] as String,
    clubId: map['clubId'] as String,
    userId: map['userId'] as String,
    displayName: map['displayName'] as String,
    attendance: Attendance.values.byName(map['attendance'] as String),
    createdAt: (map['createdAt'] as DateTime?)?.toUtc(),
  );

  final String eventId;
  final String clubId;
  final String userId;
  final String displayName;
  final Attendance attendance;
  final DateTime? createdAt;

  Map<String, Object?> toMap() => {
    'eventId': eventId,
    'clubId': clubId,
    'userId': userId,
    'displayName': displayName,
    'attendance': attendance.name,
    'createdAt': createdAt?.toUtc(),
  };

  // Etkinlik ve öğrenci başına tek belge: çift kayıt oluşamaz.
  static String documentId(String eventId, String userId) =>
      '${eventId}_$userId';
}
