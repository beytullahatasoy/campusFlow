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
    if (task.id.isNotEmpty) return _tasks.doc(task.id).set(data);
    return _changeTask(_tasks.doc(), data);
  }

  // Atanan üye yalnız bu alanı değiştirebilir.
  Future<void> changeStatus(String taskId, TaskStatus status) =>
      _tasks.doc(taskId).update({'status': status.name});

  Future<void> delete(String taskId) => _changeTask(_tasks.doc(taskId), null);

  // Taslak yayımlanırsa işlem güncel durumla tekrar denenir.
  Future<void> _changeTask(
    DocumentReference<Map<String, dynamic>> ref,
    Map<String, dynamic>? data,
  ) => _firestore.runTransaction<void>((tx) async {
    final task = data ?? (await tx.get(ref)).data();
    if (task == null) return;
    final event = _firestore
        .collection('events')
        .doc(task['eventId'] as String);
    if ((await tx.get(event)).data()?['status'] == 'draft') {
      tx.update(event, {
        'draftTaskCount': FieldValue.increment(data == null ? -1 : 1),
        'lastTaskId': ref.id,
      });
    }
    if (data == null) {
      tx.delete(ref);
    } else {
      tx.set(ref, data);
    }
  });
}
