import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AppCard extends StatelessWidget {
  const AppCard({required this.child, this.onTap, super.key});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: onTap == null
          ? child
          : InkWell(
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              onTap: onTap,
              child: child,
            ),
    );
  }
}
