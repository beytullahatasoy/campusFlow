import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/event_task.dart';

class TaskService {
  TaskService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _tasks =>
      _firestore.collection('tasks');

  // Sorgularda clubId zorunlu: güvenlik kuralı yetkiyi bu alandan denetler.
  Stream<List<EventTask>> watchForClub(String clubId) =>
      _watch(_tasks.where('clubId', isEqualTo: clubId));

  Stream<List<EventTask>> watchForEvent(String clubId, String eventId) =>
      _watch(
        _tasks
            .where('clubId', isEqualTo: clubId)
            .where('eventId', isEqualTo: eventId),
      );

  Stream<List<EventTask>> watchAssigned(String clubId, String uid) => _watch(
    _tasks
        .where('clubId', isEqualTo: clubId)
        .where('assignedTo', isEqualTo: uid),
  );

  Stream<List<EventTask>> _watch(Query<Map<String, dynamic>> query) =>
      query.snapshots().map(
        (snapshot) => snapshot.docs.map((doc) {
          final data = doc.data();
          return EventTask.fromMap(doc.id, {
            ...data,
            'dueAt': (data['dueAt'] as Timestamp).toDate(),
            'assignedAt': (data['assignedAt'] as Timestamp?)?.toDate(),
          });
        }).toList()..sort((a, b) => a.dueAt.compareTo(b.dueAt)),
      );

  // id boşsa yeni belge oluşturulur, doluysa güncellenir.
  Future<void> save(EventTask task) {
    final assigned = task.assignedAt;
    final data = {
      ...task.toMap(),
      'dueAt': Timestamp.fromDate(task.dueAt),
      // Yeni atamada zaman sunucudan alınır.
      if (task.assignedTo != null)
        'assignedAt': assigned == null
            ? FieldValue.serverTimestamp()
            : Timestamp.fromDate(assigned),
    };
    return task.id.isEmpty ? _tasks.add(data) : _tasks.doc(task.id).set(data);
  }

  // Atanan üye yalnız bu alanı değiştirebilir.
  Future<void> changeStatus(String taskId, TaskStatus status) =>
      _tasks.doc(taskId).update({'status': status.name});

  Future<void> delete(String taskId) => _tasks.doc(taskId).delete();
}
