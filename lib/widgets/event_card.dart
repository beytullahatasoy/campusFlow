import 'package:flutter/material.dart';

import '../models/campus_event.dart';
import '../models/favorites.dart';
import '../theme/app_theme.dart';
import '../utils/campus_date.dart';
import '../utils/campus_format.dart';
import 'app_card.dart';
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
        action: favorite,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.controlRadius),
                child: EventArtwork(
                  event.category,
                  imageUrl: event.imageUrl,
                  width: 72,
                  height: 84,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Başlık sağ üstteki kalbin altına girmesin.
                    Padding(
                      padding: const EdgeInsets.only(right: 32),
                      child: title,
                    ),
                    const SizedBox(height: 4),
                    details,
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return AppCard(
      onTap: onTap,
      // Koyu görselin üstünde kalp beyaz daireyle seçilir.
      action: Padding(
        padding: const EdgeInsets.all(8),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppTheme.white,
            shape: BoxShape.circle,
          ),
          child: favorite,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              EventArtwork(
                event.category,
                imageUrl: event.imageUrl,
                height: 150,
              ),
              Positioned(left: 12, top: 12, child: _DateBadge(day)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  EventCategory.labelOf(event.category),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppTheme.red,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                title,
                const SizedBox(height: 6),
                details,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Fotoğrafın üstünde gün ve ay.
class _DateBadge extends StatelessWidget {
  const _DateBadge(this.day);

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    // Tarih kartta yazıyla da var; ekran okuyucu iki kez okumasın.
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        ),
        child: Column(
          children: [
            Text(
              '${day.day}',
              style: const TextStyle(
                color: AppTheme.navy,
                fontSize: 20,
                height: 1.1,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              shortMonths[day.month - 1],
              style: const TextStyle(
                color: AppTheme.red,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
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
