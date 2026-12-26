import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AppCard extends StatelessWidget {
  const AppCard({required this.child, this.onTap, this.action, super.key});

  final Widget child;
  final VoidCallback? onTap;

  // Sağ üst köşedeki ayrı düğme. Kartın tıklama alanının dışında durur;
  // böylece ekran okuyucu ikisini ayrı düğme olarak okur.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final body = onTap == null
        ? child
        : InkWell(
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            onTap: onTap,
            child: child,
          );
    return Card(
      // İki ayrı düğme tek bir düğüm gibi birleştirilmesin.
      semanticContainer: action == null,
      child: action == null
          ? body
          : Stack(
              children: [
                SizedBox(width: double.infinity, child: body),
                Positioned(top: 4, right: 4, child: action!),
              ],
            ),
    );
  }
}
