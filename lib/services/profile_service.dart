import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';

// users koleksiyonunu okuyan ve yazan sınıf.
class ProfileService {
  ProfileService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const _timeout = Duration(seconds: 15);

  DocumentReference<Map<String, dynamic>> _document(String uid) =>
      _db.collection('users').doc(uid);

  // Profil belgesindeki her değişikliği canlı olarak iletir. Belge yoksa null.
  Stream<UserProfile?> watch(String uid) {
    return _document(uid)
        .snapshots(includeMetadataChanges: true)
        // İnternet yokken "belge yok" bilgisi yalnızca boş önbellekten gelir.
        // Sunucu onaylamadan profil yok sayılmaz.
        .where((snapshot) => snapshot.exists || !snapshot.metadata.isFromCache)
        .map((snapshot) {
          final data = snapshot.data();
          if (data == null) return null;
          return UserProfile.fromMap(uid, fromFirestore(data));
        });
  }

  // Transaction önce belgeyi sunucudan okur: ilk oluşturma tarihi korunur ve
  // internet yoksa işlem sıraya alınmadan hata verir.
  Future<void> save(UserProfile profile) async {
    final document = _document(profile.uid);
    await _db
        .runTransaction((transaction) async {
          final snapshot = await transaction.get(document);
          transaction.set(
            document,
            toFirestore(profile, snapshot.data()?['createdAt']),
          );
        })
        .timeout(_timeout);
  }

  // Firestore tarihleri Timestamp olarak verir; model DateTime kullanır.
  static Map<String, Object?> fromFirestore(Map<String, dynamic> data) {
    return data.map(
      (key, value) =>
          MapEntry(key, value is Timestamp ? value.toDate() : value),
    );
  }

  // Zaman alanlarını cihaz saati yerine sunucu saati doldurur.
  static Map<String, Object?> toFirestore(
    UserProfile profile,
    Object? existingCreatedAt,
  ) {
    return {
      ...profile.toMap(),
      'createdAt': existingCreatedAt is Timestamp
          ? existingCreatedAt
          : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
