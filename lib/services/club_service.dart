import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/club.dart';

class ClubService {
  ClubService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _clubs =>
      _firestore.collection('clubs');

  Stream<List<Club>> watchAll() => _clubs
      .orderBy('name')
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((document) => Club.fromMap(document.id, document.data()))
            .toList(),
      );

  Stream<Club?> watchClub(String clubId) =>
      _clubs.doc(clubId).snapshots().map((snapshot) {
        final data = snapshot.data();
        return data == null ? null : Club.fromMap(snapshot.id, data);
      });

  Future<void> updateProfile(
    String clubId, {
    required String description,
    required String contact,
  }) => _clubs.doc(clubId).update({
    'description': description.trim(),
    'contact': contact.trim(),
  });
}
