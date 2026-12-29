import 'package:flutter/material.dart';

import '../../data/student_data.dart';
import '../../models/campus_event.dart';
import '../../models/favorites.dart';
import '../../theme/app_theme.dart';
import '../../utils/campus_date.dart';
import '../../utils/turkish_search.dart';
import '../../widgets/category_filter.dart';
import '../../widgets/club_load_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/event_card.dart';
import '../../widgets/search_field.dart';
import '../../widgets/student_page.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({
    required this.data,
    required this.now,
    required this.onEvent,
    required this.categoryShortcut,
    required this.shortcutRevision,
    required this.favorites,
    this.queryShortcut = '',
    this.loading = false,
    this.error,
    this.onRetry,
    super.key,
  });

  final StudentData data;
  final DateTime now;
  final ValueChanged<CampusEvent> onEvent;
  final String? categoryShortcut;
  final int shortcutRevision;
  final String queryShortcut;
  final Favorites favorites;
  final bool loading;
  final Object? error;
  final VoidCallback? onRetry;

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  final _search = TextEditingController();
  String? _category;
  DateTime? _day;
  bool _archive = false;

  @override
  void didUpdateWidget(covariant EventListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.shortcutRevision != widget.shortcutRevision) {
      _category = widget.categoryShortcut;
      _day = null;
      _archive = false;
      _search.text = widget.queryShortcut;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final today = campusDay(widget.now);
    final selected = await showDatePicker(
      context: context,
      currentDate: today,
      initialDate: _day ?? today,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 2, 12, 31),
    );
    if (!mounted || selected == null) return;
    setState(() => _day = selected);
  }

  @override
  Widget build(BuildContext context) {
    final day = _day;
    final allEvents = widget.data.events;
    final events = allEvents.where((event) {
      return event.isArchived(widget.now) == _archive &&
          (_category == null || _category == event.category) &&
          (day == null || eventOccursOn(event.startsAt, event.endsAt, day)) &&
          matchesSearch(_search.text, [
            event.title,
            widget.data.clubName(event.clubId),
            event.description,
          ]);
    }).toList();
    final ordered = _archive ? events.reversed : events;

    return StudentPage(
      title: 'Etkinlikler',
      description: 'Kampüs buluşmalarını tarihe ve ilgi alanına göre bul.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SearchField(
            controller: _search,
            label: 'Etkinlik veya topluluk ara',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          CategoryFilter(
            categories: allEvents.map((event) => event.category).toSet(),
            selected: _category,
            onChanged: (category) => setState(() => _category = category),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: _chooseDate,
                icon: const Icon(Icons.calendar_month_outlined, size: 18),
                label: Text(
                  day == null
                      ? 'Tarih seç'
                      : MaterialLocalizations.of(context).formatMediumDate(day),
                ),
              ),
              if (day != null)
                IconButton(
                  onPressed: () => setState(() => _day = null),
                  icon: const Icon(Icons.close),
                  tooltip: 'Tarih filtresini kaldır',
                ),
              FilterChip(
                label: const Text('Geçmiş ve iptal'),
                selected: _archive,
                onSelected: (show) => setState(() => _archive = show),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (widget.loading || widget.error != null)
            ClubLoadState(error: widget.error, onRetry: widget.onRetry)
          else if (events.isEmpty)
            const EmptyState(message: 'Filtrelerine uygun etkinlik bulunamadı.')
          else ...[
            Text(
              '${events.length} etkinlik',
              style: const TextStyle(color: AppTheme.muted),
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final columns = width >= 940 ? 3 : (width >= 610 ? 2 : 1);
                const gap = 16.0;
                final cardWidth = (width - gap * (columns - 1)) / columns;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final event in ordered)
                      SizedBox(
                        width: cardWidth,
                        child: EventCard(
                          event: event,
                          clubName: widget.data.clubName(event.clubId),
                          now: widget.now,
                          favorites: widget.favorites,
                          onTap: () => widget.onEvent(event),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
