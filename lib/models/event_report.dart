// Tamamlanan etkinliğin faaliyet raporu. Etkinlik başına tek belgedir.
class EventReport {
  const EventReport({
    required this.eventId,
    required this.clubId,
    required this.purpose,
    required this.activities,
    required this.outcomes,
    required this.evaluation,
    this.updatedAt,
  });

  factory EventReport.fromMap(Map<String, Object?> map) => EventReport(
    eventId: map['eventId'] as String,
    clubId: map['clubId'] as String,
    purpose: map['purpose'] as String,
    activities: map['activities'] as String,
    outcomes: map['outcomes'] as String,
    evaluation: map['evaluation'] as String,
    updatedAt: (map['updatedAt'] as DateTime?)?.toUtc(),
  );

  final String eventId;
  final String clubId;
  final String purpose;
  final String activities;
  final String outcomes;
  final String evaluation;
  final DateTime? updatedAt;

  Map<String, Object?> toMap() => {
    'eventId': eventId,
    'clubId': clubId,
    'purpose': purpose,
    'activities': activities,
    'outcomes': outcomes,
    'evaluation': evaluation,
    'updatedAt': updatedAt?.toUtc(),
  };
}
