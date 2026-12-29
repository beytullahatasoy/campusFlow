import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/registration.dart';

class RegistrationService {
  RegistrationService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _registrations =>
      _firestore.collection('registrations');

  Stream<List<Registration>> watchForUser(String uid) =>
      _watch(_registrations.where('userId', isEqualTo: uid));

  Stream<List<Registration>> watchForClub(String clubId) =>
      _watch(_registrations.where('clubId', isEqualTo: clubId));

  Stream<List<Registration>> watchForEvent(String clubId, String eventId) =>
      _watch(
        _registrations
            .where('clubId', isEqualTo: clubId)
            .where('eventId', isEqualTo: eventId),
      );

  Stream<List<Registration>> _watch(Query<Map<String, dynamic>> query) =>
      query.snapshots().map(
        (snapshot) => snapshot.docs.map((doc) {
          final data = doc.data();
          return Registration.fromMap({
            ...data,
            'createdAt': (data['createdAt'] as Timestamp?)?.toDate(),
          });
        }).toList()..sort((a, b) => a.displayName.compareTo(b.displayName)),
      );

  Future<void> register({
    required String eventId,
    required String clubId,
    required String userId,
    required String displayName,
  }) {
    final registration = Registration(
      eventId: eventId,
      clubId: clubId,
      userId: userId,
      displayName: displayName,
    );
    return _registrations.doc(Registration.documentId(eventId, userId)).set({
      ...registration.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> cancel(String eventId, String userId) =>
      _registrations.doc(Registration.documentId(eventId, userId)).delete();

  Future<void> setAttendance(Registration item, Attendance attendance) =>
      _registrations
          .doc(Registration.documentId(item.eventId, item.userId))
          .update({'attendance': attendance.name});
}
