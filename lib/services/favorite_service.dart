import 'package:cloud_firestore/cloud_firestore.dart';

// users/{uid}/favorites/{eventId}: her favori ayrı bir belgedir.
class FavoriteService {
  FavoriteService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _favorites(String uid) =>
      _firestore.collection('users').doc(uid).collection('favorites');

  Stream<Set<String>> watch(String uid) =>
      _favorites(uid)
          .snapshots()
          .map((snapshot) => snapshot.docs.map((doc) => doc.id).toSet());

  Future<void> add(String uid, String eventId) =>
      _favorites(uid)
          .doc(eventId)
          .set({'eventId': eventId, 'savedAt': FieldValue.serverTimestamp()});

  Future<void> remove(String uid, String eventId) =>
      _favorites(uid).doc(eventId).delete();
}
