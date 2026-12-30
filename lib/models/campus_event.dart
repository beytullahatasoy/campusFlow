enum EventCategory {
  technology('Teknoloji'),
  arts('Kültür ve sanat'),
  sports('Spor');

  const EventCategory(this.label);

  final String label;

  static String labelOf(String key) {
    for (final category in values) {
      if (category.name == key) return category.label;
    }
    return key;
  }
}

enum EventType {
  physical('Yüz yüze'),
  online('Çevrimiçi');

  const EventType(this.label);
  final String label;
}

enum EventStatus {
  draft('Taslak'),
  published('Yayında'),
  cancelled('İptal edildi'),
  completed('Tamamlandı');

  const EventStatus(this.label);
  final String label;
}

class CampusEvent {
  const CampusEvent({
    required this.id,
    required this.title,
    required this.clubId,
    required this.category,
    required this.startsAt,
    required this.endsAt,
    required this.type,
    required this.venue,
    required this.description,
    required this.status,
    required this.createdAt,
    this.outdoor = false,
    this.speaker,
    this.imageUrl,
    this.publishedAt,
    this.updatedAt,
  });

  // Date fields in these maps are Dart DateTime values. The data adapter
  // translates between DateTime and the storage layer's timestamp type.
  factory CampusEvent.fromMap(String id, Map<String, Object?> map) {
    return CampusEvent(
      id: id,
      clubId: map['clubId'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      category: map['category'] as String,
      startsAt: (map['startsAt'] as DateTime).toUtc(),
      endsAt: (map['endsAt'] as DateTime).toUtc(),
      type: EventType.values.byName(map['type'] as String),
      venue: map['venue'] as String,
      outdoor: map['outdoor'] as bool? ?? false,
      speaker: map['speaker'] as String?,
      imageUrl: map['imageUrl'] as String?,
      status: EventStatus.values.byName(map['status'] as String),
      createdAt: (map['createdAt'] as DateTime).toUtc(),
      publishedAt: (map['publishedAt'] as DateTime?)?.toUtc(),
      updatedAt: (map['updatedAt'] as DateTime?)?.toUtc(),
    );
  }

  final String id;
  final String title;
  final String clubId;
  final String category;
  final DateTime startsAt;
  final DateTime endsAt;
  final EventType type;
  final String venue;
  final String description;
  final bool outdoor;
  final String? speaker;
  final String? imageUrl;
  final EventStatus status;
  final DateTime createdAt;
  // Bildirimler için: yayımlanma ve son değişiklik zamanı.
  final DateTime? publishedAt;
  final DateTime? updatedAt;

  // Bitiş saati geçen etkinlik, yönetici henüz "tamamlandı" yapmamış olsa bile
  // artık güncel değildir.
  bool hasEnded(DateTime now) => !endsAt.isAfter(now);

  bool isOngoing(DateTime now) => !startsAt.isAfter(now) && !hasEnded(now);

  // İptal edilen veya tamamlanan etkinlik ve görevleri artık değiştirilemez.
  bool get isClosed =>
      status == EventStatus.cancelled || status == EventStatus.completed;

  // Güncel etkinlik listelerinden çıkıp "Geçmiş ve iptal" bölümüne düşer mi?
  bool isArchived(DateTime now) => isClosed || hasEnded(now);

  // Kayıt yalnızca yayında ve henüz başlamamış etkinliklere alınır.
  bool acceptsParticipation(DateTime now) =>
      status == EventStatus.published && startsAt.isAfter(now);

  // Kullanıcıya gösterilecek durum metni, kayıtlı duruma ve saate bağlıdır.
  String statusLabel(DateTime now) {
    if (status != EventStatus.published) return status.label;
    if (hasEnded(now)) return 'Sona erdi';
    if (isOngoing(now)) return 'Devam ediyor';
    return 'Yaklaşan';
  }

  Map<String, Object?> toMap() => {
    'clubId': clubId,
    'title': title,
    'description': description,
    'category': category,
    'startsAt': startsAt.toUtc(),
    'endsAt': endsAt.toUtc(),
    'type': type.name,
    'venue': venue,
    'outdoor': outdoor,
    'speaker': speaker,
    'imageUrl': imageUrl,
    'status': status.name,
    'createdAt': createdAt.toUtc(),
    if (publishedAt != null) 'publishedAt': publishedAt!.toUtc(),
    if (updatedAt != null) 'updatedAt': updatedAt!.toUtc(),
  };
}
