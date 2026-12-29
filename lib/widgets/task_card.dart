import 'package:flutter/material.dart';

import '../models/event_task.dart';
import '../theme/app_theme.dart';
import '../utils/campus_format.dart';
import 'app_card.dart';

// Görevin bilgisi ve durum seçimi. Yönetici ve atanan üye aynı kartı kullanır.
class TaskCard extends StatelessWidget {
  const TaskCard({
    required this.task,
    required this.details,
    required this.onStatus,
    this.actions = const [],
    super.key,
  });

  final EventTask task;
  final String details;
  final ValueChanged<TaskStatus>? onStatus;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ...actions,
            ],
          ),
          Text(
            '$details\nSon tarih: ${campusDate(task.dueAt)}',
            style: const TextStyle(color: AppTheme.muted),
          ),
          if (task.description.isNotEmpty) Text(task.description),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final status in TaskStatus.values)
                ChoiceChip(
                  label: Text(status.label),
                  selected: task.status == status,
                  onSelected: onStatus == null
                      ? null
                      : (_) {
                          if (task.status != status) onStatus!(status);
                        },
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
