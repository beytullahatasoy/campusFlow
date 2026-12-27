import 'package:flutter/material.dart';

import '../utils/error_messages.dart';
import 'empty_state.dart';

class ClubLoadState extends StatelessWidget {
  const ClubLoadState({this.error, this.onRetry, super.key});

  final Object? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (error == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: CircularProgressIndicator(semanticsLabel: 'Yükleniyor'),
        ),
      );
    }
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
