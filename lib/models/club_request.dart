enum RequestStatus {
  pending('Başvurun inceleniyor'),
  approved('Onaylandı'),
  rejected('Reddedildi');

  const RequestStatus(this.label);
  final String label;
}

// Topluluk başkanlığı başvurusu. Kişi başına tek belgedir (clubRequests/{uid}).
// clubId boşsa yeni topluluk açılması isteniyor demektir.
class ClubRequest {
  const ClubRequest({
    required this.userId,
    required this.displayName,
    required this.email,
    required this.clubName,
    required this.category,
    required this.description,
    required this.contact,
    required this.advisorName,
    required this.advisorEmail,
    this.clubId,
    this.status = RequestStatus.pending,
    this.rejectReason = '',
    this.createdAt,
    this.decidedAt,
  });

  factory ClubRequest.fromMap(Map<String, Object?> map) => ClubRequest(
    userId: map['userId'] as String,
    displayName: map['displayName'] as String,
    email: map['email'] as String,
    clubId: map['clubId'] as String?,
    clubName: map['clubName'] as String,
    category: map['category'] as String,
    description: map['description'] as String,
    contact: map['contact'] as String,
    advisorName: map['advisorName'] as String,
    advisorEmail: map['advisorEmail'] as String,
    status: RequestStatus.values.byName(map['status'] as String),
    rejectReason: map['rejectReason'] as String? ?? '',
    createdAt: (map['createdAt'] as DateTime?)?.toUtc(),
    decidedAt: (map['decidedAt'] as DateTime?)?.toUtc(),
  );

  final String userId;
  final String displayName;
  final String email;
  final String? clubId;
  final String clubName;
  final String category;
  final String description;
  final String contact;
  final String advisorName;
  final String advisorEmail;
  final RequestStatus status;
  final String rejectReason;
  final DateTime? createdAt;
  final DateTime? decidedAt;

  // Başvuranın gönderdiği alanlar; tarihleri servis sunucu saatiyle ekler.
  Map<String, Object?> toMap() => {
    'userId': userId,
    'displayName': displayName,
    'email': email,
    'clubId': clubId,
    'clubName': clubName,
    'category': category,
    'description': description,
    'contact': contact,
    'advisorName': advisorName,
    'advisorEmail': advisorEmail,
    'status': status.name,
    'rejectReason': rejectReason,
  };
}
