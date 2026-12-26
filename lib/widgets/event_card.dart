import 'package:flutter/material.dart';

import '../models/campus_event.dart';
import '../models/favorites.dart';
import '../theme/app_theme.dart';
import '../utils/campus_date.dart';
import '../utils/campus_format.dart';
import 'app_card.dart';
import 'club_card.dart';
import 'event_artwork.dart';
import 'event_status_label.dart';
import 'favorite_button.dart';

class EventCard extends StatelessWidget {
  const EventCard({
    required this.event,
    required this.clubName,
    required this.now,
    required this.onTap,
    required this.favorites,
    this.compact = false,
    super.key,
  });

  final CampusEvent event;
  final String clubName;
  final DateTime now;
  final VoidCallback onTap;
  final Favorites favorites;

  // Liste satırı görünümü; değilse üstte renkli alanı olan büyük kart.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final day = campusDay(event.startsAt);
    final date =
        '${day.day} ${shortMonths[day.month - 1]} · '
        '${campusClock(event.startsAt)}';
    final cancelled = event.status == EventStatus.cancelled;

    final title = Text(
      event.title,
      style: theme.textTheme.titleMedium?.copyWith(
        color: AppTheme.navy,
        fontWeight: FontWeight.w800,
        decoration: cancelled ? TextDecoration.lineThrough : null,
      ),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _InfoLine(Icons.schedule, date),
        _InfoLine(
          event.type == EventType.online
              ? Icons.videocam_outlined
              : Icons.place_outlined,
          event.type == EventType.online ? 'Çevrim içi' : event.venue,
        ),
        _InfoLine(Icons.groups_outlined, clubName),
        const SizedBox(height: 8),
        EventStatusLabel(event: event, now: now),
      ],
    );
    final favorite = FavoriteButton(favorites: favorites, eventId: event.id);

    if (compact) {
      return AppCard(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClubMark(category: event.category),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [title, const SizedBox(height: 4), details],
                ),
              ),
              favorite,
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
            padding: const EdgeInsets.fromLTRB(16, 8, 4, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 6),
                          Text(
                            EventCategory.labelOf(event.category),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: AppTheme.red,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          title,
                        ],
                      ),
                    ),
                    favorite,
                  ],
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: details,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 15, color: AppTheme.muted),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppTheme.muted, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
