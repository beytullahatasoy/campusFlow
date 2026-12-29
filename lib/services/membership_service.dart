import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/membership.dart';

class MembershipService {
  MembershipService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _memberships =>
      _firestore.collection('memberships');

  Stream<List<Membership>> watchForUser(String uid) =>
      _watch(_memberships.where('userId', isEqualTo: uid));

  Stream<List<Membership>> watchForClub(String clubId) =>
      _watch(_memberships.where('clubId', isEqualTo: clubId));

  Stream<List<Membership>> _watch(Query<Map<String, dynamic>> query) => query
      .snapshots(includeMetadataChanges: true)
      .where((snapshot) => !snapshot.metadata.hasPendingWrites)
      .map(
        (snapshot) => snapshot.docs.map((document) {
          final data = document.data();
          return Membership.fromMap({
            ...data,
            'createdAt': (data['createdAt'] as Timestamp?)?.toDate(),
            'updatedAt': (data['updatedAt'] as Timestamp?)?.toDate(),
          });
        }).toList(),
      );

  Future<void> apply({
    required String clubId,
    required String userId,
    required String displayName,
  }) {
    final membership = Membership(
      clubId: clubId,
      userId: userId,
      displayName: displayName,
      status: MembershipStatus.pending,
      createdAt: null,
    );
    return _memberships.doc(Membership.documentId(clubId, userId)).set({
      ...membership.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> changeStatus(Membership membership, MembershipStatus status) =>
      _memberships
          .doc(Membership.documentId(membership.clubId, membership.userId))
          .update({
            'status': status.name,
            'updatedAt': FieldValue.serverTimestamp(),
          });
}
