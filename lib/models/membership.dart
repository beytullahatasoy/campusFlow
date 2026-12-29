enum MembershipStatus {
  pending('Başvuru bekliyor'),
  approved('Üyesin'),
  rejected('Reddedildi'),
  removed('Üyelik sonlandırıldı');

  const MembershipStatus(this.label);

  final String label;
}

class Membership {
  const Membership({
    required this.clubId,
    required this.userId,
    required this.displayName,
    required this.status,
    required this.createdAt,
    this.updatedAt,
  });

  factory Membership.fromMap(Map<String, Object?> map) => Membership(
    clubId: map['clubId'] as String,
    userId: map['userId'] as String,
    displayName: map['displayName'] as String,
    status: MembershipStatus.values.byName(map['status'] as String),
    createdAt: (map['createdAt'] as DateTime?)?.toUtc(),
    updatedAt: (map['updatedAt'] as DateTime?)?.toUtc(),
  );

  final String clubId;
  final String userId;
  final String displayName;
  final MembershipStatus status;
  final DateTime? createdAt;
  // Son durum değişikliği; servis sunucu saatiyle yazar.
  final DateTime? updatedAt;

  Map<String, Object?> toMap() => {
    'clubId': clubId,
    'userId': userId,
    'displayName': displayName,
    'status': status.name,
    'createdAt': createdAt?.toUtc(),
  };

  static String documentId(String clubId, String userId) => '${clubId}_$userId';
}
