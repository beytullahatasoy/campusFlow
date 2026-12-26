import 'package:flutter/material.dart';

import '../../data/student_data.dart';
import '../../models/campus_event.dart';
import '../../models/club.dart';
import '../../theme/app_theme.dart';
import '../../widgets/club_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/event_card.dart';
import '../../widgets/student_page.dart';

class StudentHomeScreen extends StatelessWidget {
  const StudentHomeScreen({
    required this.data,
    required this.now,
    required this.onEvent,
    required this.onClub,
    required this.onBrowseEvents,
    required this.onBrowseClubs,
    super.key,
  });

  final StudentData data;
  final DateTime now;
  final ValueChanged<CampusEvent> onEvent;
  final ValueChanged<Club> onClub;
  final ValueChanged<String?> onBrowseEvents;
  final VoidCallback onBrowseClubs;

  @override
  Widget build(BuildContext context) {
    // Devam eden etkinlikler de bitene kadar ana sayfada kalır.
    final upcoming = data.events
        .where(
          (event) =>
              event.status == EventStatus.published && !event.hasEnded(now),
        )
        .toList();
    final featured = upcoming.take(2).toList();
    final categories = upcoming.map((event) => event.category).toSet();

    return StudentPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CampusBanner(onBrowse: () => onBrowseEvents(null)),
          const SizedBox(height: 12),
          const Text(
            'Etkinlik ve topluluk bilgileri şimdilik örnek veridir.',
            style: TextStyle(color: AppTheme.muted),
          ),
          const SizedBox(height: 12),
          if (categories.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final category in categories)
                  ActionChip(
                    label: Text(EventCategory.labelOf(category)),
                    backgroundColor: AppTheme.white,
                    side: const BorderSide(color: AppTheme.border),
                    onPressed: () => onBrowseEvents(category),
                  ),
              ],
            ),
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final events = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeading(
                    'Yaklaşan etkinlikler',
                    onSeeAll: () => onBrowseEvents(null),
                  ),
                  const SizedBox(height: 10),
                  if (featured.isEmpty)
                    const EmptyState(message: 'Yaklaşan etkinlik bulunmuyor.')
                  else
                    for (final event in featured)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: EventCard(
                          event: event,
                          clubName: data.clubName(event.clubId),
                          now: now,
                          onTap: () => onEvent(event),
                          compact: true,
                        ),
                      ),
                ],
              );
              final clubs = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeading(
                    'Toplulukları keşfet',
                    onSeeAll: onBrowseClubs,
                  ),
                  const SizedBox(height: 10),
                  if (data.clubs.isEmpty)
                    const EmptyState(
                      message: 'Gösterilecek topluluk bulunmuyor.',
                    )
                  else
                    for (final club in data.clubs.take(3))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ClubCard(club: club, onTap: () => onClub(club)),
                      ),
                ],
              );
              if (constraints.maxWidth < 760) {
                return Column(
                  children: [events, const SizedBox(height: 18), clubs],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: events),
                  const SizedBox(width: 28),
                  Expanded(flex: 2, child: clubs),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CampusBanner extends StatelessWidget {
  const _CampusBanner({required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 670;
        final textTheme = Theme.of(context).textTheme;
        return ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: ColoredBox(
            color: AppTheme.navy,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/campus-hero.jpg',
                    fit: BoxFit.cover,
                    alignment: wide
                        ? Alignment.center
                        : const Alignment(.32, 0),
                    excludeFromSemantics: true,
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: wide
                            ? const [
                                Color(0xF0202B55),
                                Color(0xC0202B55),
                                Color(0x00202B55),
                              ]
                            : const [
                                Color(0xF0202B55),
                                Color(0xCB202B55),
                                Color(0x83202B55),
                              ],
                        stops: const [0, .43, 1],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 540),
                      child: Padding(
                        padding: EdgeInsets.all(wide ? 42 : 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kütahya Dumlupınar Üniversitesi',
                              style: textTheme.labelLarge?.copyWith(
                                color: AppTheme.mutedGold,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Kampüsü keşfet',
                              style:
                                  (wide
                                          ? textTheme.displaySmall
                                          : textTheme.headlineLarge)
                                      ?.copyWith(
                                        color: AppTheme.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Atölyeler, kültür ve spor buluşmaları, öğrenci toplulukları.',
                              style: textTheme.bodyLarge?.copyWith(
                                color: const Color(0xFFF2F1F7),
                              ),
                            ),
                            const SizedBox(height: 24),
                            FilledButton.icon(
                              onPressed: onBrowse,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.mutedGold,
                                foregroundColor: AppTheme.navy,
                              ),
                              icon: const Icon(Icons.arrow_forward_rounded),
                              label: const Text('Etkinlikleri keşfet'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
