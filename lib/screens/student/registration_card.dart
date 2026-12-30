import 'package:flutter/material.dart';

import '../../models/campus_event.dart';
import '../../models/registration.dart';
import '../../models/user_profile.dart';
import '../../services/registration_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/error_messages.dart';
import '../../utils/slow_write.dart';
import '../../widgets/app_button.dart';
import '../../widgets/confirm_action.dart';
import '../../widgets/live_data.dart';

// Etkinlik detayındaki kayıt bölümü: kayıt ol, iptal et, yoklama sonucu.
class RegistrationCard extends StatefulWidget {
  const RegistrationCard({
    required this.event,
    required this.now,
    required this.profile,
    required this.service,
    super.key,
  });

  final CampusEvent event;
  final ValueNotifier<DateTime> now;
  final UserProfile profile;
  final RegistrationService service;

  @override
  State<RegistrationCard> createState() => _RegistrationCardState();
}

class _RegistrationCardState extends State<RegistrationCard> {
  bool _busy = false;
  String? _error;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await waitForWrite(context, action());
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _register() => _run(
    () => widget.service.register(
      eventId: widget.event.id,
      clubId: widget.event.clubId,
      userId: widget.profile.uid,
      displayName: widget.profile.displayName,
    ),
  );

  Future<void> _cancel() async {
    final confirmed = await confirmAction(
      context,
      title: 'Kaydın iptal edilsin mi?',
      message: widget.event.title,
      action: 'Kaydı iptal et',
    );
    if (!confirmed || !mounted) return;
    await _run(
      () => widget.service.cancel(widget.event.id, widget.profile.uid),
    );
  }

  @override
  Widget build(BuildContext context) => LiveData<List<Registration>>(
    open: () => widget.service.watchForUser(widget.profile.uid),
    builder: (context, registrations) {
      final mine = registrations
          .where((item) => item.eventId == widget.event.id)
          .firstOrNull;
      return ValueListenableBuilder<DateTime>(
        valueListenable: widget.now,
        builder: (context, now, _) {
          final open = widget.event.acceptsParticipation(now);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (mine != null) ...[
                const Text(
                  'Bu etkinliğe kayıtlısın.',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                if (!open) Text('Yoklama: ${mine.attendance.label}'),
                if (open) ...[
                  const SizedBox(height: 8),
                  AppButton(
                    label: 'Kaydımı iptal et',
                    outlined: true,
                    loading: _busy,
                    onPressed: _cancel,
                  ),
                ],
              ] else if (open)
                AppButton(
                  label: 'Kayıt ol',
                  loading: _busy,
                  onPressed: _register,
                )
              else
                // Düğmenin neden olmadığı açıkça yazılır.
                const Text(
                  'Bu etkinlik için katılım alınmıyor.',
                  style: TextStyle(color: AppTheme.muted),
                ),
              if (_error case final message?) ...[
                const SizedBox(height: 8),
                Text(message, style: const TextStyle(color: AppTheme.red)),
              ],
            ],
          );
        },
      );
    },
  );
}
