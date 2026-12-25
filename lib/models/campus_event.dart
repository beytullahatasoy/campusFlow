enum EventCategory {
  technology('Teknoloji'),
  arts('Kültür ve sanat'),
  sports('Spor');

  const EventCategory(this.label);

  final String label;
}

class CampusEvent {
  const CampusEvent({
    required this.title,
    required this.club,
    required this.category,
    required this.startsAt,
    required this.venue,
    required this.description,
  });

  final String title;
  final String club;
  final EventCategory category;
  final DateTime startsAt;
  final String venue;
  final String description;
}
