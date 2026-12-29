import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/club_request.dart';

// Başkanlık başvuruları ve sistem yöneticisinin kararları.
class ClubRequestService {
  ClubRequestService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _requests =>
      _firestore.collection('clubRequests');

  DocumentReference<Map<String, dynamic>> _club(String id) =>
      _firestore.collection('clubs').doc(id);

  // admins/{uid} belgesi yalnız Firebase Console'dan eklenir.
  Stream<bool> watchIsAdmin(String uid) => _firestore
      .collection('admins')
      .doc(uid)
      .snapshots()
      .map((snapshot) => snapshot.exists);

  Stream<ClubRequest?> watchMine(String uid) =>
      _requests.doc(uid).snapshots().map((snapshot) {
        final data = snapshot.data();
        return data == null ? null : _fromData(data);
      });

  Stream<List<ClubRequest>> watchAll() => _requests.snapshots().map(
    (snapshot) =>
        snapshot.docs.map((doc) => _fromData(doc.data())).toList()
          ..sort((a, b) => a.displayName.compareTo(b.displayName)),
  );

  ClubRequest _fromData(Map<String, dynamic> data) => ClubRequest.fromMap({
    ...data,
    'createdAt': (data['createdAt'] as Timestamp?)?.toDate(),
    'decidedAt': (data['decidedAt'] as Timestamp?)?.toDate(),
  });

  Future<void> submit(ClubRequest request) => _requests.doc(request.userId).set(
    {...request.toMap(), 'createdAt': FieldValue.serverTimestamp()},
  );

  // Topluluk yazması ve başvuru kararı tek pakette (batch) gider: ikisi birden
  // olur ya da hiçbiri olmaz.
  Future<void> approve(ClubRequest request) {
    final batch = _firestore.batch();
    final existing = request.clubId;
    final club = existing == null
        ? _firestore.collection('clubs').doc()
        : _club(existing);
    if (existing == null) {
      batch.set(club, {
        'name': request.clubName,
        'description': request.description,
        'category': request.category,
        'contact': request.contact,
        'adminUids': [request.userId],
        'logoUrl': null,
      });
    } else {
      batch.update(club, {
        'adminUids': FieldValue.arrayUnion([request.userId]),
      });
    }
    batch.update(_requests.doc(request.userId), {
      'status': RequestStatus.approved.name,
      'clubId': club.id,
      'rejectReason': '',
      'decidedAt': FieldValue.serverTimestamp(),
    });
    return batch.commit();
  }

  Future<void> reject(ClubRequest request, String reason) =>
      _requests.doc(request.userId).update(_rejection(reason));

  // Onaylanmış yetkiyi geri alır.
  Future<void> revoke(ClubRequest request, String reason) {
    final batch = _firestore.batch();
    batch.update(_club(request.clubId!), {
      'adminUids': FieldValue.arrayRemove([request.userId]),
    });
    batch.update(_requests.doc(request.userId), _rejection(reason));
    return batch.commit();
  }

  Map<String, Object> _rejection(String reason) => {
    'status': RequestStatus.rejected.name,
    'rejectReason': reason.trim(),
    'decidedAt': FieldValue.serverTimestamp(),
  };
}
