import 'package:flutter/material.dart';

import '../../models/campus_event.dart';
import '../../models/event_task.dart';
import '../../models/membership.dart';
import '../../services/campus_services.dart';
import '../../utils/error_messages.dart';
import '../../utils/slow_write.dart';
import '../../widgets/app_button.dart';
import '../../widgets/confirm_action.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/live_data.dart';
import '../../widgets/student_page.dart';
import '../../widgets/task_card.dart';
import 'task_form_screen.dart';

// Bir etkinliğin hazırlık görevleri ve ilerleme çubuğu.
class EventTasksScreen extends StatelessWidget {
  const EventTasksScreen({
    required this.event,
    required this.services,
    super.key,
  });

  final CampusEvent event;
  final CampusServices services;

  // Yazma hatasını tek yerde gösterir.
  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await waitForWrite(context, action());
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(error))));
    }
  }

  void _openForm(
    BuildContext context,
    List<Membership> members, [
    EventTask? task,
  ]) {
    // Kimlik form açılırken belirlenir; hata sonrası yeniden kaydetmek aynı
    // belgeyi yazar, ikinci görev oluşmaz.
    final taskId = task?.id ?? services.tasks.newId();
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(
          taskId: taskId,
          eventId: event.id,
          clubId: event.clubId,
          members: members,
          task: task,
          onSave: task == null ? services.tasks.create : services.tasks.save,
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, EventTask task) async {
    final confirmed = await confirmAction(
      context,
      title: 'Görev silinsin mi?',
      message: task.title,
      action: 'Sil',
    );
    if (!confirmed || !context.mounted) return;
    await _run(context, () => services.tasks.delete(task.id));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Hazırlık görevleri')),
    body: StudentPage(
      maxWidth: 800,
      title: event.title,
      child: LiveData<List<Membership>>(
        open: () => services.memberships.watchForClub(event.clubId),
        builder: (context, memberships) {
          final members = memberships
              .where((item) => item.status == MembershipStatus.approved)
              .toList();
          return LiveData<List<EventTask>>(
            open: () => services.tasks.watchForEvent(event.clubId, event.id),
            // Etkinlik ekran açıkken kapanırsa düğmeler de kalkar.
            builder: (context, tasks) => LiveData<CampusEvent?>(
              open: () => services.events.watchEvent(event.id),
              builder: (context, current) =>
                  _list(context, current ?? event, members, tasks),
            ),
          );
        },
      ),
    ),
  );

  Widget _list(
    BuildContext context,
    CampusEvent event,
    List<Membership> members,
    List<EventTask> tasks,
  ) {
    final progress = TaskProgress(tasks);
    String assignee(EventTask task) {
      if (task.assignedTo == null) return 'Atanmadı';
      final member = members
          .where((item) => item.userId == task.assignedTo)
          .firstOrNull;
      return member == null
          ? 'Atanan kişinin üyeliği sonlanmış'
          : 'Atanan: ${member.displayName}';
    }

    final open = !event.isClosed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(progress.label),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: progress.ratio),
        const SizedBox(height: 16),
        if (open)
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: 'Görev ekle',
              onPressed: () => _openForm(context, members),
            ),
          )
        else
          Text('${event.status.label}: görevler değiştirilemez.'),
        const SizedBox(height: 12),
        if (tasks.isEmpty)
          const EmptyState(
            message: 'Henüz görev yok.',
            icon: Icons.checklist_rounded,
          ),
        for (final task in tasks)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TaskCard(
              task: task,
              details: assignee(task),
              onStatus: !open
                  ? null
                  : (status) => _run(
                      context,
                      () => services.tasks.changeStatus(task.id, status),
                    ),
              actions: [
                if (open) ...[
                  IconButton(
                    tooltip: 'Görevi düzenle',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _openForm(context, members, task),
                  ),
                  IconButton(
                    tooltip: 'Görevi sil',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(context, task),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
