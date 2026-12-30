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

  // Yeni görevin kimliği (henüz bir şey yazılmaz).
  String newId() => _tasks.doc().id;

  Future<void> create(EventTask task) =>
      _changeTask(_tasks.doc(task.id), _toData(task));

  Future<void> save(EventTask task) => _tasks.doc(task.id).set(_toData(task));

  Map<String, dynamic> _toData(EventTask task) {
    final assigned = task.assignedAt;
    return {
      ...task.toMap(),
      'dueAt': Timestamp.fromDate(task.dueAt),
      // Yeni atamada zaman sunucudan alınır.
      if (task.assignedTo != null)
        'assignedAt': assigned == null
            ? FieldValue.serverTimestamp()
            : Timestamp.fromDate(assigned),
    };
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
    final current = (await tx.get(event)).data();
    // Yanıtı kaybolan ekleme yeniden denendiyse sayaç ikinci kez artmaz.
    final alreadyAdded = data != null && current?['lastTaskId'] == ref.id;
    if (current?['status'] == 'draft' && !alreadyAdded) {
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
