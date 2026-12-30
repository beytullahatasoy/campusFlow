import 'package:flutter/material.dart';

import '../models/favorites.dart';
import '../theme/app_theme.dart';
import '../utils/error_messages.dart';
import '../utils/slow_write.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    required this.favorites,
    required this.eventId,
    super.key,
  });

  final Favorites favorites;
  final String eventId;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: favorites,
      builder: (context, ids, _) {
        final saved = ids.contains(eventId);
        return IconButton(
          tooltip: saved ? 'Favorilerden çıkar' : 'Favorilere ekle',
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            try {
              await waitForWrite(context, favorites.toggle(eventId));
            } catch (error) {
              messenger.showSnackBar(
                SnackBar(content: Text(errorMessage(error))),
              );
            }
          },
          icon: Icon(
            saved ? Icons.favorite : Icons.favorite_border,
            color: saved ? AppTheme.red : AppTheme.muted,
          ),
        );
      },
    );
  }
}
