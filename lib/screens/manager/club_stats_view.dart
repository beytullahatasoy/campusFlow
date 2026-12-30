import 'package:flutter/material.dart';

import '../../models/campus_event.dart';
import '../../models/club_stats.dart';
import '../../models/event_task.dart';
import '../../models/membership.dart';
import '../../models/registration.dart';
import '../../services/campus_services.dart';
import '../../widgets/app_card.dart';
import '../../widgets/live_data.dart';

// Dört canlı listeyi dinleyip özet sayıları gösterir.
class ClubStatsView extends StatelessWidget {
  const ClubStatsView({
    required this.clubId,
    required this.services,
    super.key,
  });

  final String clubId;
  final CampusServices services;

  @override
  Widget build(BuildContext context) => LiveData<List<Membership>>(
    open: () => services.memberships.watchForClub(clubId),
    builder: (context, memberships) => LiveData<List<CampusEvent>>(
      open: () => services.events.watchForClub(clubId),
      builder: (context, events) => LiveData<List<Registration>>(
        open: () => services.registrations.watchForClub(clubId),
        builder: (context, registrations) => LiveData<List<EventTask>>(
          open: () => services.tasks.watchForClub(clubId),
          builder: (context, tasks) => _cards(
            context,
            ClubStats(
              memberships: memberships,
              events: events,
              registrations: registrations,
              tasks: tasks,
            ),
          ),
        ),
      ),
    ),
  );

  Widget _cards(BuildContext context, ClubStats stats) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final (label, value) in [
            ('Onaylı üye', '${stats.members}'),
            ('Toplam etkinlik', '${stats.totalEvents}'),
            ('Yayında', '${stats.publishedEvents}'),
            ('Tamamlanan', '${stats.completedEvents}'),
            ('Kayıt', '${stats.registrations}'),
            (
              'Tamamlananlarda katılım',
              '${stats.attended} (%${stats.attendancePercent})',
            ),
          ])
            SizedBox(
              width: 150,
              child: AppCard(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label),
                      Text(
                        value,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 16),
      Text(stats.taskProgress.label),
      const SizedBox(height: 8),
      LinearProgressIndicator(value: stats.taskProgress.ratio),
    ],
  );
}
