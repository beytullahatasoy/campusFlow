import 'package:flutter/material.dart';

import '../../models/campus_event.dart';
import '../../models/registration.dart';
import '../../services/registration_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/error_messages.dart';
import '../../utils/slow_write.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/live_data.dart';
import '../../widgets/student_page.dart';

// Katılımcı listesi ve manuel yoklama. Yoklama başlangıçtan tamamlanana kadar
// işaretlenebilir; tamamlanınca salt okunurdur.
class ParticipantsScreen extends StatelessWidget {
  const ParticipantsScreen({
    required this.event,
    required this.service,
    this.clock = DateTime.now,
    super.key,
  });

  final CampusEvent event;
  final RegistrationService service;
  final DateTime Function() clock;

  bool get _open =>
      event.status == EventStatus.published && !event.startsAt.isAfter(clock());

  Future<void> _mark(
    BuildContext context,
    Registration item,
    Attendance attendance,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await waitForWrite(context, service.setAttendance(item, attendance));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(error))));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Katılımcılar')),
    body: StudentPage(
      maxWidth: 800,
      title: event.title,
      child: LiveData<List<Registration>>(
        open: () => service.watchForEvent(event.clubId, event.id),
        builder: (context, items) {
          final present = items
              .where((item) => item.attendance == Attendance.present)
              .length;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${items.length} kayıt · $present katıldı'),
              if (!_open)
                Text(
                  event.status == EventStatus.completed
                      ? 'Etkinlik tamamlandı; yoklama değiştirilemez.'
                      : 'Yoklama, yayımlanan etkinlik başlayınca alınır.',
                  style: const TextStyle(color: AppTheme.muted),
                ),
              const SizedBox(height: 12),
              if (items.isEmpty)
                const EmptyState(
                  message: 'Henüz kayıt yok.',
                  icon: Icons.people_outline,
                ),
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.displayName,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          if (!_open)
                            Text(item.attendance.label)
                          else
                            Wrap(
                              spacing: 8,
                              children: [
                                for (final value in [
                                  Attendance.present,
                                  Attendance.absent,
                                ])
                                  ChoiceChip(
                                    label: Text(value.label),
                                    selected: item.attendance == value,
                                    onSelected: (_) =>
                                        _mark(context, item, value),
                                  ),
                              ],
                            ),
                        ],
                      ),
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
