import 'package:flutter/material.dart';

import '../../data/student_data.dart';
import '../../models/event_task.dart';
import '../../models/membership.dart';
import '../../services/campus_services.dart';
import '../../utils/error_messages.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/live_data.dart';
import '../../widgets/student_page.dart';
import '../../widgets/task_card.dart';

// Görevlerim: yalnız onaylı üyesi olunan toplulukların görevleri sorgulanır.
// Üyelik sonlanırsa bölüm canlı olarak kaybolur.
class MyTasksScreen extends StatelessWidget {
  const MyTasksScreen({required this.data, required this.services, super.key});

  final StudentData data;
  final CampusServices services;

  Future<void> _changeStatus(
    BuildContext context,
    EventTask task,
    TaskStatus status,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await services.tasks.changeStatus(task.id, status);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(error))));
    }
  }

  String _eventTitle(String eventId) =>
      data.events.where((event) => event.id == eventId).firstOrNull?.title ??
      'Yayımlanmamış etkinlik';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Görevlerim')),
    body: StudentPage(
      maxWidth: 800,
      child: LiveData<List<Membership>>(
        open: () => services.memberships.watchForUser(data.profile.uid),
        builder: (context, memberships) {
          final clubs = memberships
              .where((item) => item.status == MembershipStatus.approved)
              .map((item) => item.clubId);
          if (clubs.isEmpty) {
            return const EmptyState(
              message: 'Görevler onaylı topluluk üyelerine atanır.',
              icon: Icons.checklist_rounded,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final clubId in clubs) _clubTasks(clubId)],
          );
        },
      ),
    ),
  );

  Widget _clubTasks(String clubId) => LiveData<List<EventTask>>(
    key: ValueKey(clubId),
    open: () => services.tasks.watchAssigned(clubId, data.profile.uid),
    builder: (context, tasks) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(data.clubName(clubId)),
        const SizedBox(height: 8),
        if (tasks.isEmpty)
          const EmptyState(
            message: 'Sana atanmış görev yok.',
            icon: Icons.checklist_rounded,
          ),
        for (final task in tasks)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TaskCard(
              task: task,
              details: _eventTitle(task.eventId),
              onStatus: (status) => _changeStatus(context, task, status),
            ),
          ),
        const SizedBox(height: 16),
      ],
    ),
  );
}
