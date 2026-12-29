import 'package:flutter/material.dart';

import '../../models/app_notification.dart';
import '../../services/notification_center.dart';
import '../../utils/campus_format.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/student_page.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    required this.center,
    required this.now,
    required this.onOpen,
    super.key,
  });

  final NotificationCenter center;
  final ValueNotifier<DateTime> now;
  final ValueChanged<AppNotification> onOpen;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // Ekran açıkken okunmamışlar belli kalsın diye kapanırken işaretlenir.
  @override
  void dispose() {
    widget.center.markSeen().catchError(
      (Object error) => debugPrint('Okundu bilgisi yazılamadı: $error'),
    );
    super.dispose();
  }

  IconData _icon(NotificationKind kind) => switch (kind) {
    NotificationKind.event => Icons.local_activity_outlined,
    NotificationKind.membership => Icons.groups_outlined,
    NotificationKind.task => Icons.checklist_rounded,
    NotificationKind.request => Icons.verified_outlined,
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Bildirimler')),
    body: StudentPage(
      maxWidth: 700,
      child: ListenableBuilder(
        listenable: Listenable.merge([widget.center, widget.now]),
        builder: (context, _) {
          final items = widget.center.items(widget.now.value);
          if (items.isEmpty) {
            return const EmptyState(
              message:
                  'Henüz bildirimin yok. Bir topluluğu takip et veya bir '
                  'etkinliğe kayıt ol.',
              icon: Icons.notifications_none,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    child: ListTile(
                      leading: Icon(_icon(item.kind)),
                      title: Text(
                        item.title,
                        style: TextStyle(
                          fontWeight: widget.center.isUnread(item)
                              ? FontWeight.w800
                              : FontWeight.w400,
                        ),
                      ),
                      subtitle: Text(
                        '${item.message}\n${campusDateTime(item.time)}',
                      ),
                      isThreeLine: true,
                      onTap: () => widget.onOpen(item),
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
