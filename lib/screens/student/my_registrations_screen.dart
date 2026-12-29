import 'package:flutter/material.dart';

import '../../data/student_data.dart';
import '../../models/campus_event.dart';
import '../../models/registration.dart';
import '../../services/registration_service.dart';
import '../../utils/campus_format.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/live_data.dart';
import '../../widgets/student_page.dart';

// Katılımlarım: kayıtlı etkinlikler ve yoklama sonucu (salt okunur).
class MyRegistrationsScreen extends StatelessWidget {
  const MyRegistrationsScreen({
    required this.data,
    required this.service,
    required this.onEvent,
    super.key,
  });

  final StudentData data;
  final RegistrationService service;
  final ValueChanged<CampusEvent> onEvent;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Katılımlarım')),
    body: StudentPage(
      maxWidth: 800,
      child: LiveData<List<Registration>>(
        open: () => service.watchForUser(data.profile.uid),
        builder: (context, registrations) {
          final rows = [
            for (final event in data.events)
              for (final item in registrations)
                if (item.eventId == event.id) (event, item),
          ];
          if (rows.isEmpty) {
            return const EmptyState(
              message: 'Henüz bir etkinliğe kayıt olmadın.',
              icon: Icons.event_available_outlined,
            );
          }
          return Column(
            children: [
              for (final (event, item) in rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    child: ListTile(
                      title: Text(event.title),
                      subtitle: Text(
                        '${campusDateTime(event.startsAt)} · '
                        '${data.clubName(event.clubId)}\n'
                        '${event.status == EventStatus.cancelled ? event.status.label : item.attendance.label}',
                      ),
                      isThreeLine: true,
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => onEvent(event),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}
