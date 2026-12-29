import 'package:flutter/material.dart';

import 'club_load_state.dart';

// Bir Firestore akışını dinleyen ortak bileşen. Bekleme ve hata görünümünü tek
// yerde toplar; "Tekrar dene" akışı yeniden açar.
class LiveData<T> extends StatefulWidget {
  const LiveData({required this.open, required this.builder, super.key});

  // Akışı açan fonksiyon. build() içinde değil, State'te bir kez çağrılır.
  final Stream<T> Function() open;
  final Widget Function(BuildContext context, T data) builder;

  @override
  State<LiveData<T>> createState() => _LiveDataState<T>();
}

class _LiveDataState<T> extends State<LiveData<T>> {
  late Stream<T> _stream = widget.open();

  @override
  Widget build(BuildContext context) => StreamBuilder<T>(
    stream: _stream,
    builder: (context, snapshot) {
      if (snapshot.hasError ||
          snapshot.connectionState == ConnectionState.waiting) {
        return ClubLoadState(
          error: snapshot.error,
          onRetry: () => setState(() => _stream = widget.open()),
        );
      }
      return widget.builder(context, snapshot.data as T);
    },
  );
}
