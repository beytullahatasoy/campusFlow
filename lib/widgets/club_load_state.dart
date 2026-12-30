import 'dart:async';

import 'package:flutter/material.dart';

import '../utils/error_messages.dart';
import 'empty_state.dart';

class ClubLoadState extends StatelessWidget {
  const ClubLoadState({this.error, this.onRetry, super.key});

  final Object? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (error == null) return _Loading(onRetry: onRetry);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmptyState(message: errorMessage(error!), icon: Icons.error_outline),
        if (onRetry != null)
          Center(
            child: TextButton(
              onPressed: onRetry,
              child: const Text('Tekrar dene'),
            ),
          ),
      ],
    );
  }
}

// Yükleme uzarsa nedenini söyler ve yeniden deneme sunar.
class _Loading extends StatefulWidget {
  const _Loading({this.onRetry});

  final VoidCallback? onRetry;

  @override
  State<_Loading> createState() => _LoadingState();
}

class _LoadingState extends State<_Loading> {
  late final Timer _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(
      const Duration(seconds: 10),
      () => setState(() => _slow = true),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(semanticsLabel: 'Yükleniyor'),
          if (_slow) ...[
            const SizedBox(height: 16),
            const Text(
              'Yükleme uzun sürdü. İnternet bağlantını kontrol et.',
              textAlign: TextAlign.center,
            ),
            if (widget.onRetry != null)
              TextButton(
                onPressed: widget.onRetry,
                child: const Text('Tekrar dene'),
              ),
          ],
        ],
      ),
    ),
  );
}
