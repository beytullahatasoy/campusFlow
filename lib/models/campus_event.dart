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
  };
}
