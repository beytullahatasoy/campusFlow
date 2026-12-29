import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/campus_event.dart';

// events koleksiyonu. Ekranlar Firestore'u doğrudan çağırmaz.
class EventService {
  EventService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _events =>
      _firestore.collection('events');

  // Öğrencinin görebildiği etkinlikler. Sorgudaki status filtresi güvenlik
  // kuralıyla aynıdır; filtresiz sorgu reddedilir.
  Stream<List<CampusEvent>> watchPublic() => _watch(
    _events.where(
      'status',
      whereIn: [
        EventStatus.published.name,
        EventStatus.cancelled.name,
        EventStatus.completed.name,
      ],
    ),
  );

  // Yöneticinin topluluğuna ait tüm etkinlikler (taslaklar dahil).
  Stream<List<CampusEvent>> watchForClub(String clubId) =>
      _watch(_events.where('clubId', isEqualTo: clubId));

  // Takvimdeki "Topluluğum" filtresi: yönetilen toplulukların bütün planları.
  Stream<List<CampusEvent>> watchForClubs(List<String> clubIds) =>
      _watch(_events.where('clubId', whereIn: clubIds));

  Stream<CampusEvent?> watchEvent(String eventId) =>
      _events.doc(eventId).snapshots().map((snapshot) {
        final data = snapshot.data();
        return data == null ? null : _fromData(snapshot.id, data);
      });

  Stream<List<CampusEvent>> _watch(Query<Map<String, dynamic>> query) =>
      query.snapshots().map(
        (snapshot) =>
            snapshot.docs.map((doc) => _fromData(doc.id, doc.data())).toList()
              ..sort((a, b) => a.startsAt.compareTo(b.startsAt)),
      );

  // Firestore Timestamp → Dart DateTime. Sunucu saati henüz gelmediyse
  // createdAt geçici olarak cihaz saatidir.
  CampusEvent _fromData(String id, Map<String, dynamic> data) {
    DateTime? date(String key) => (data[key] as Timestamp?)?.toDate();
    return CampusEvent.fromMap(id, {
      ...data,
      'startsAt': date('startsAt'),
      'endsAt': date('endsAt'),
      'createdAt': date('createdAt') ?? DateTime.now(),
      'publishedAt': date('publishedAt'),
      'updatedAt': date('updatedAt'),
    });
  }

  Map<String, Object?> _toData(CampusEvent event) => {
    ...event.toMap(),
    'startsAt': Timestamp.fromDate(event.startsAt),
    'endsAt': Timestamp.fromDate(event.endsAt),
  };

  // Yeni etkinlik her zaman taslaktır.
  Future<void> create(CampusEvent event) => _events.add({
    ..._toData(event),
    'status': EventStatus.draft.name,
    'draftTaskCount': 0,
    'createdAt': FieldValue.serverTimestamp(),
  });

  // Bilgiler güncellenir; topluluk, durum ve oluşturma tarihi korunur.
  Future<void> update(CampusEvent event) {
    final data = _toData(event)
      ..remove('clubId')
      ..remove('status')
      ..remove('createdAt')
      ..remove('publishedAt')
      ..['updatedAt'] = FieldValue.serverTimestamp();
    return _events.doc(event.id).update(data);
  }

  Future<void> changeStatus(String eventId, EventStatus status) =>
      _events.doc(eventId).update({
        'status': status.name,
        'updatedAt': FieldValue.serverTimestamp(),
        if (status == EventStatus.published)
          'publishedAt': FieldValue.serverTimestamp(),
      });

  // Yalnızca taslaklar silinebilir (kural da bunu denetler).
  Future<void> delete(String eventId) => _events.doc(eventId).delete();
}
