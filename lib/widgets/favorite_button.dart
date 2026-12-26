import 'package:flutter/material.dart';

import '../models/favorites.dart';
import '../theme/app_theme.dart';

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
          onPressed: () => favorites.toggle(eventId),
          icon: Icon(
            saved ? Icons.favorite : Icons.favorite_border,
            color: saved ? AppTheme.red : AppTheme.muted,
          ),
        );
      },
    );
  }
}
