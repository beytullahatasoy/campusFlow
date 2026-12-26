import 'package:flutter/foundation.dart';

// Favori etkinlik kimlikleri. Değer değişince onu dinleyen kalp düğmeleri
// kendini yeniden çizer. Yalnızca bellekte tutulur; oturum kapanınca silinir.
class Favorites extends ValueNotifier<Set<String>> {
  Favorites() : super(const {});

  bool contains(String eventId) => value.contains(eventId);

  void toggle(String eventId) {
    final ids = {...value};
    if (!ids.remove(eventId)) ids.add(eventId);
    value = Set.unmodifiable(ids);
  }
}
