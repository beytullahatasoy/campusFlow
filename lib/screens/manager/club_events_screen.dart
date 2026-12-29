import 'package:flutter/material.dart';

import '../../models/campus_event.dart';
import '../../models/club.dart';
import '../../services/campus_services.dart';
import '../../utils/campus_format.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/live_data.dart';
import '../../widgets/student_page.dart';
import 'event_form_screen.dart';
import 'manage_event_screen.dart';

enum _Filter {
  draft('Taslak'),
  published('Yayında'),
  past('Geçmiş');

  const _Filter(this.label);
  final String label;

  bool matches(CampusEvent event) => switch (this) {
    draft => event.status == EventStatus.draft,
    published => event.status == EventStatus.published,
    past =>
      event.status == EventStatus.completed ||
          event.status == EventStatus.cancelled,
  };
}

class ClubEventsScreen extends StatefulWidget {
  const ClubEventsScreen({
    required this.club,
    required this.services,
    super.key,
  });

  final Club club;
  final CampusServices services;

  @override
  State<ClubEventsScreen> createState() => _ClubEventsScreenState();
}

class _ClubEventsScreenState extends State<ClubEventsScreen> {
  _Filter _filter = _Filter.draft;

  Future<void> _create() => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => EventFormScreen(
        clubId: widget.club.id,
        onSave: widget.services.events.create,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Etkinliklerim')),
    body: StudentPage(
      maxWidth: 800,
      title: widget.club.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(label: 'Yeni etkinlik', onPressed: _create),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final filter in _Filter.values)
                ChoiceChip(
                  label: Text(filter.label),
                  selected: _filter == filter,
                  onSelected: (_) => setState(() => _filter = filter),
                ),
            ],
          ),
          const SizedBox(height: 16),
          LiveData<List<CampusEvent>>(
            open: () => widget.services.events.watchForClub(widget.club.id),
            builder: (context, all) {
              final events = all.where(_filter.matches).toList();
              if (events.isEmpty) {
                return const EmptyState(
                  message: 'Bu bölümde etkinlik yok.',
                  icon: Icons.event_busy_outlined,
                );
              }
              return Column(
                children: [
                  for (final event in events)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AppCard(
                        child: ListTile(
                          title: Text(event.title),
                          subtitle: Text(
                            '${campusDateTime(event.startsAt)} · '
                            '${event.status.label}',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              builder: (_) => ManageEventScreen(
                                eventId: event.id,
                                services: widget.services,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    ),
  );
}
