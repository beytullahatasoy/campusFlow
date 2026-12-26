import 'package:flutter/material.dart';

import '../models/campus_event.dart';
import '../theme/app_theme.dart';
import '../utils/campus_date.dart';
import 'app_card.dart';
import 'club_card.dart';
import 'event_artwork.dart';
import 'event_status_label.dart';

class EventCard extends StatelessWidget {
  const EventCard({
    required this.event,
    required this.clubName,
    required this.now,
    required this.onTap,
    this.compact = false,
    super.key,
  });

  final CampusEvent event;
  final String clubName;
  final DateTime now;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // "Yayında" etiketi yalnızca henüz başlamamış etkinlikte gizlenir.
    final showStatus = !event.acceptsParticipation(now);
    final localizations = MaterialLocalizations.of(context);
    final date = localizations.formatMediumDate(campusDay(event.startsAt));
    if (compact) {
      final time = localizations.formatTimeOfDay(
        TimeOfDay.fromDateTime(campusTime(event.startsAt)),
        alwaysUse24HourFormat: true,
      );
      return AppCard(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ClubMark(category: event.category),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppTheme.navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$date · $time · $clubName',
                      style: const TextStyle(color: AppTheme.muted),
                    ),
                    if (showStatus) ...[
                      const SizedBox(height: 6),
                      EventStatusLabel(event: event, now: now),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppTheme.navy),
            ],
          ),
        ),
      );
    }

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EventArtwork(event.category),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppTheme.mutedGold,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Text(date, style: theme.textTheme.labelMedium),
                      ),
                    ),
                    Text(
                      EventCategory.labelOf(event.category),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppTheme.muted,
                      ),
                    ),
                    if (showStatus) EventStatusLabel(event: event, now: now),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  event.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  clubName,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.muted,
                  ),
                ),
                const SizedBox(height: 18),
                const Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Etkinliği incele',
                        style: TextStyle(
                          color: AppTheme.navy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: 7),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 17,
                      color: AppTheme.navy,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
