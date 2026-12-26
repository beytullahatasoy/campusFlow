import 'package:flutter/material.dart';

import '../models/campus_event.dart';
import '../theme/app_theme.dart';

// Etkinliğin durumu renk, simge ve metinle birlikte gösterilir; yalnızca renge
// güvenilmez.
class EventStatusLabel extends StatelessWidget {
  const EventStatusLabel({required this.event, required this.now, super.key});

  final CampusEvent event;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final (ink, background, icon) = switch (event) {
      _ when event.status == EventStatus.cancelled => (
        AppTheme.red,
        AppTheme.redTint,
        Icons.block,
      ),
      _ when event.status == EventStatus.completed || event.hasEnded(now) => (
        AppTheme.muted,
        AppTheme.greyTint,
        Icons.check_circle_outline,
      ),
      _ when event.isOngoing(now) => (
        AppTheme.green,
        AppTheme.greenTint,
        Icons.play_circle_outline,
      ),
      _ => (AppTheme.navy, AppTheme.navyTint, Icons.schedule),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: background,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: ink),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                event.statusLabel(now),
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: ink, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
