import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/event_report.dart';

// reports/{eventId}
class ReportService {
  ReportService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _report(String eventId) =>
      _firestore.collection('reports').doc(eventId);

  Stream<EventReport?> watch(String eventId) =>
      _report(eventId).snapshots().map((snapshot) {
        final data = snapshot.data();
        if (data == null) return null;
        return EventReport.fromMap({
          ...data,
          'updatedAt': (data['updatedAt'] as Timestamp?)?.toDate(),
        });
      });

  // Aynı belgeye yazıldığı için etkinlik başına tek rapor kalır.
  Future<void> save(EventReport report) =>
      _report(report.eventId)
          .set({...report.toMap(), 'updatedAt': FieldValue.serverTimestamp()});
}
