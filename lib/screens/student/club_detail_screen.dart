import 'package:flutter/material.dart';

import '../../models/campus_event.dart';
import '../../models/club.dart';
import '../../models/favorites.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/club_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/event_card.dart';
import '../../widgets/student_page.dart';

class ClubDetailScreen extends StatelessWidget {
  const ClubDetailScreen({
    required this.club,
    required this.events,
    required this.now,
    required this.onEvent,
    required this.favorites,
    super.key,
  });

  final Club club;
  final Iterable<CampusEvent> events;
  final DateTime now;
  final ValueChanged<CampusEvent> onEvent;
  final Favorites favorites;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Topluluk detayı')),
      body: StudentPage(
        maxWidth: 720,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClubMark(category: club.category, size: 62),
                    const SizedBox(height: 16),
                    Text(
                      EventCategory.labelOf(club.category),
                      style: const TextStyle(
                        color: AppTheme.red,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      club.name,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: AppTheme.navy,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      club.description,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Örnek iletişim adresi',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SelectableText(club.contact),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const SectionHeading('Yayımlanan etkinlikler'),
            const SizedBox(height: 12),
            if (events.isEmpty)
              const EmptyState(
                message: 'Bu topluluğun yayımlanan etkinliği yok.',
              )
            else
              for (final event in events)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: EventCard(
                    event: event,
                    clubName: club.name,
                    now: now,
                    favorites: favorites,
                    compact: true,
                    onTap: () => onEvent(event),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
