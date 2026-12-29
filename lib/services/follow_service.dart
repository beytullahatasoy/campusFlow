import 'package:cloud_firestore/cloud_firestore.dart';

// users/{uid}/follows/{clubId}: üyelik gerektirmeden topluluk takibi.
// users/{uid}/meta/notifications: bildirimlerin en son ne zaman okunduğu.
class FollowService {
  FollowService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _firestore.collection('users').doc(uid);

  Stream<Set<String>> watch(String uid) =>
      _user(uid)
          .collection('follows')
          .snapshots()
          .map((snapshot) => snapshot.docs.map((doc) => doc.id).toSet());

  Future<void> follow(String uid, String clubId) =>
      _user(uid)
          .collection('follows')
          .doc(clubId)
          .set({'clubId': clubId, 'followedAt': FieldValue.serverTimestamp()});

  Future<void> unfollow(String uid, String clubId) =>
      _user(uid).collection('follows').doc(clubId).delete();

  DocumentReference<Map<String, dynamic>> _seen(String uid) =>
      _user(uid).collection('meta').doc('notifications');

  Stream<DateTime?> watchSeenAt(String uid) => _seen(uid)
      .snapshots()
      .map((snapshot) => (snapshot.data()?['seenAt'] as Timestamp?)?.toDate());

  Future<void> markSeen(String uid) =>
      _seen(uid).set({'seenAt': FieldValue.serverTimestamp()});
}
