import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/favorite_service.dart';

// Favori etkinlik kimlikleri. Değer değişince onu dinleyen kalp düğmeleri
// kendini yeniden çizer. Servis verilirse liste Firestore'dan gelir ve kalıcıdır;
// verilmezse (testler) yalnızca bellekte tutulur.
class Favorites extends ValueNotifier<Set<String>> {
  Favorites({FavoriteService? service, String uid = '', this.requireSignIn})
    : _service = service,
      _uid = uid,
      super(const {}) {
    _subscription = service
        ?.watch(uid)
        .listen(
          (ids) => value = Set.unmodifiable(ids),
          onError: (Object error) => debugPrint('Favoriler okunamadı: $error'),
        );
  }

  // Verilirse (misafir) favori eklenmez, giriş istenir.
  final void Function()? requireSignIn;
  final FavoriteService? _service;
  final String _uid;
  StreamSubscription<Set<String>>? _subscription;

  bool contains(String eventId) => value.contains(eventId);

  Future<void> toggle(String eventId) {
    if (requireSignIn case final ask?) {
      ask();
      return Future.value();
    }
    final saved = value.contains(eventId);
    final service = _service;
    if (service != null) {
      // Firestore yerel önbelleği hemen günceller; akış yeni listeyi yayınlar.
      return saved ? service.remove(_uid, eventId) : service.add(_uid, eventId);
    }
    value = Set.unmodifiable(
      saved ? value.difference({eventId}) : {...value, eventId},
    );
    return Future.value();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
