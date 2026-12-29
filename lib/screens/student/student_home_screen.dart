import 'package:flutter/material.dart';

import '../../data/student_data.dart';
import '../../models/campus_event.dart';
import '../../models/club.dart';
import '../../models/favorites.dart';
import '../../theme/app_theme.dart';
import '../../theme/category_style.dart';
import '../../widgets/club_card.dart';
import '../../widgets/club_load_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/event_card.dart';
import '../../widgets/search_field.dart';
import '../../widgets/student_page.dart';
import '../../widgets/user_avatar.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({
    required this.data,
    required this.now,
    required this.favorites,
    required this.onEvent,
    required this.onClub,
    required this.onBrowseEvents,
    required this.onBrowseClubs,
    this.onOpenProfile,
    this.photoUrl,
    this.clubsLoading = false,
    this.clubsError,
    this.onRetryClubs,
    this.eventsLoading = false,
    this.eventsError,
    this.onRetryEvents,
    super.key,
  });

  final StudentData data;
  final DateTime now;
  final Favorites favorites;
  final ValueChanged<CampusEvent> onEvent;
  final ValueChanged<Club> onClub;

  // Etkinlikler sekmesini isteğe bağlı kategori veya aramayla açar.
  final void Function({String? category, String query}) onBrowseEvents;
  final VoidCallback onBrowseClubs;
  // null: misafir; profil düğmesi gösterilmez.
  final VoidCallback? onOpenProfile;
  final String? photoUrl;
  final bool clubsLoading;
  final Object? clubsError;
  final VoidCallback? onRetryClubs;
  final bool eventsLoading;
  final Object? eventsError;
  final VoidCallback? onRetryEvents;

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _submitSearch(String query) {
    if (query.trim().isEmpty) return;
    widget.onBrowseEvents(query: query);
    _search.clear();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final now = widget.now;
    final published = data.events.where(
      (event) => event.status == EventStatus.published && !event.hasEnded(now),
    );
    // Devam edenler ayrı başlıkta, bitene kadar ana sayfada kalır.
    final ongoing = published.where((event) => event.isOngoing(now)).toList();
    final upcoming = published.where((event) => !event.isOngoing(now)).toList();
    final categories = published.map((event) => event.category).toSet();
    final firstName = data.profile.displayName.trim().split(' ').first;

    Widget card(CampusEvent event) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: EventCard(
        event: event,
        clubName: data.clubName(event.clubId),
        now: now,
        favorites: widget.favorites,
        onTap: () => widget.onEvent(event),
        compact: true,
      ),
    );

    return StudentPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      firstName.isEmpty ? 'Merhaba' : 'Merhaba, $firstName',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: AppTheme.navy,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const Text(
                      'Kampüste neler var, bir bak.',
                      style: TextStyle(color: AppTheme.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (widget.onOpenProfile != null)
                IconButton(
                  tooltip: 'Profilim',
                  onPressed: widget.onOpenProfile,
                  icon: UserAvatar(
                    name: data.profile.displayName,
                    photoUrl: widget.photoUrl,
                    radius: 22,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SearchField(
            controller: _search,
            label: 'Etkinlik ara',
            onChanged: (_) {},
            onSubmitted: _submitSearch,
          ),
          if (categories.isNotEmpty) ...[
            const SizedBox(height: 10),
            // Tek satır: sığmayan kategoriler yana kaydırılır.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: 8,
                children: [
                  for (final category in categories)
                    ActionChip(
                      avatar: Icon(
                        categoryStyle(category).icon,
                        size: 18,
                        color: categoryStyle(category).ink,
                      ),
                      backgroundColor: categoryStyle(category).background,
                      side: BorderSide.none,
                      label: Text(EventCategory.labelOf(category)),
                      onPressed: () =>
                          widget.onBrowseEvents(category: category),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          _CampusBanner(onBrowse: () => widget.onBrowseEvents()),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final events = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (ongoing.isNotEmpty) ...[
                    const SectionHeading('Şu anda devam ediyor'),
                    const SizedBox(height: 10),
                    for (final event in ongoing) card(event),
                    const SizedBox(height: 10),
                  ],
                  SectionHeading(
                    'Yaklaşan etkinlikler',
                    onSeeAll: () => widget.onBrowseEvents(),
                  ),
                  const SizedBox(height: 10),
                  if (widget.eventsLoading || widget.eventsError != null)
                    ClubLoadState(
                      error: widget.eventsError,
                      onRetry: widget.onRetryEvents,
                    )
                  else if (upcoming.isEmpty)
                    const EmptyState(
                      message: 'Yaklaşan etkinlik bulunmuyor.',
                      icon: Icons.event_busy_outlined,
                    )
                  else ...[
                    // En yakın etkinlik büyük görselle öne çıkar.
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: EventCard(
                        event: upcoming.first,
                        clubName: data.clubName(upcoming.first.clubId),
                        now: now,
                        favorites: widget.favorites,
                        onTap: () => widget.onEvent(upcoming.first),
                      ),
                    ),
                    for (final event in upcoming.skip(1).take(2)) card(event),
                  ],
                ],
              );
              final clubs = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeading(
                    'Toplulukları keşfet',
                    onSeeAll: widget.onBrowseClubs,
                  ),
                  const SizedBox(height: 10),
                  if (widget.clubsLoading || widget.clubsError != null)
                    ClubLoadState(
                      error: widget.clubsError,
                      onRetry: widget.onRetryClubs,
                    )
                  else if (data.clubs.isEmpty)
                    const EmptyState(
                      message: 'Gösterilecek topluluk bulunmuyor.',
                    )
                  else
                    for (final club in data.clubs.take(3))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ClubCard(
                          club: club,
                          onTap: () => widget.onClub(club),
                        ),
                      ),
                ],
              );
              if (constraints.maxWidth < 760) {
                return Column(
                  children: [events, const SizedBox(height: 14), clubs],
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      child: ColoredBox(
        color: AppTheme.navy,
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/campus-hero.jpg',
                fit: BoxFit.cover,
                alignment: const Alignment(.32, 0),
                excludeFromSemantics: true,
              ),
            ),
            // Yazı solda: örtü solda koyu, sağda fotoğraf açık kalır.
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xF2202B55),
                      Color(0xB3202B55),
                      Color(0x1A202B55),
                    ],
                    stops: [0, .55, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kampüsü keşfet',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Kütahya Dumlupınar Üniversitesi',
                      style: TextStyle(color: AppTheme.mutedGold),
                    ),
                    const SizedBox(height: 12),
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
          ],
        ),
      ),
    );
  }
}
