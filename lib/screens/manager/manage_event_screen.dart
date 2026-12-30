import 'package:flutter/material.dart';

import '../../models/campus_event.dart';
import '../../services/campus_services.dart';
import '../../theme/app_theme.dart';
import '../../utils/campus_format.dart';
import '../../utils/error_messages.dart';
import '../../utils/slow_write.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/confirm_action.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/event_status_label.dart';
import '../../widgets/live_data.dart';
import '../../widgets/student_page.dart';
import 'event_form_screen.dart';
import 'event_tasks_screen.dart';
import 'participants_screen.dart';
import 'report_screen.dart';

// Tek bir etkinliğin yönetimi: düzenle, yayımla, iptal et, tamamla, sil.
class ManageEventScreen extends StatefulWidget {
  const ManageEventScreen({
    required this.eventId,
    required this.services,
    this.clock = DateTime.now,
    super.key,
  });

  final String eventId;
  final CampusServices services;
  final DateTime Function() clock;

  @override
  State<ManageEventScreen> createState() => _ManageEventScreenState();
}

class _ManageEventScreenState extends State<ManageEventScreen> {
  bool _busy = false;

  // Bütün yazma işlemleri buradan geçer: çift tıklama engellenir, hata
  // kullanıcıya gösterilir.
  Future<bool> _run(Future<void> Function() action) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      await waitForWrite(context, action());
      return true;
    } catch (error) {
      if (mounted) _message(errorMessage(error));
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _changeStatus(CampusEvent event, EventStatus status) async {
    final (title, message, action) = switch (status) {
      EventStatus.published => (
        'Etkinlik yayımlansın mı?',
        'Öğrenciler etkinliği görebilecek.',
        'Yayımla',
      ),
      EventStatus.cancelled => (
        'Etkinlik iptal edilsin mi?',
        'Yeni kayıt alınmaz; bu işlem geri alınamaz.',
        'İptal et',
      ),
      _ => (
        'Etkinlik tamamlansın mı?',
        'Etkinlik arşive alınır ve değiştirilemez.',
        'Tamamla',
      ),
    };
    final confirmed = await confirmAction(
      context,
      title: title,
      message: message,
      action: action,
    );
    if (!confirmed || !mounted) return;
    await _run(() => widget.services.events.changeStatus(event.id, status));
  }

  Future<void> _delete(CampusEvent event) async {
    final confirmed = await confirmAction(
      context,
      title: 'Taslak silinsin mi?',
      message: 'Silinen taslak geri getirilemez.',
      action: 'Sil',
    );
    if (!confirmed || !mounted) return;
    final navigator = Navigator.of(context);
    // Bağlı görevi olan taslak silinmez; sahipsiz görev kalmasın.
    var hasTasks = false;
    final checked = await _run(() async {
      final tasks = await widget.services.tasks
          .watchForEvent(event.clubId, event.id)
          .first;
      hasTasks = tasks.isNotEmpty;
    });
    if (!checked || !mounted) return;
    if (hasTasks) return _message('Önce bu etkinliğin görevlerini sil.');
    final deleted = await _run(() => widget.services.events.delete(event.id));
    // Yavaş silmede kullanıcı geri çıkmış olabilir; başka sayfa kapatılmaz.
    if (deleted && mounted) navigator.pop();
  }

  void _open(Widget screen) =>
      Navigator.of(context)
          .push<void>(MaterialPageRoute(builder: (_) => screen));

  void _edit(CampusEvent event) => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => EventFormScreen(
        clubId: event.clubId,
        event: event,
        onSave: widget.services.events.update,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Etkinlik yönetimi')),
    body: StudentPage(
      maxWidth: 800,
      child: LiveData<CampusEvent?>(
        open: () => widget.services.events.watchEvent(widget.eventId),
        builder: (context, event) => event == null
            ? const EmptyState(message: 'Etkinlik bulunamadı.')
            : _details(event),
      ),
    ),
  );

  Widget _details(CampusEvent event) {
    final now = widget.clock();
    final draft = event.status == EventStatus.draft;
    final published = event.status == EventStatus.published;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                if (draft)
                  Text(event.status.label)
                else
                  EventStatusLabel(event: event, now: now),
                const SizedBox(height: 8),
                Text(
                  '${campusDateTime(event.startsAt)} – '
                  '${campusDateTime(event.endsAt)}',
                ),
                Text('${event.type.label} · ${event.venue}'),
                const SizedBox(height: 8),
                Text(event.description),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (draft || published)
              AppButton(
                label: 'Düzenle',
                outlined: true,
                onPressed: _busy ? null : () => _edit(event),
              ),
            if (draft) ...[
              AppButton(
                label: 'Yayımla',
                // Süresi geçmiş taslak yayımlanamaz.
                onPressed: _busy || event.hasEnded(now)
                    ? null
                    : () => _changeStatus(event, EventStatus.published),
              ),
              AppButton(
                label: 'Taslağı sil',
                outlined: true,
                onPressed: _busy ? null : () => _delete(event),
              ),
            ],
            if (published) ...[
              AppButton(
                label: 'Etkinliği iptal et',
                outlined: true,
                onPressed: _busy
                    ? null
                    : () => _changeStatus(event, EventStatus.cancelled),
              ),
              if (event.hasEnded(now))
                AppButton(
                  label: 'Tamamlandı işaretle',
                  onPressed: _busy
                      ? null
                      : () => _changeStatus(event, EventStatus.completed),
                ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        if (event.status == EventStatus.completed) ...[
          AppCard(
            child: ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Faaliyet raporu'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _open(
                ReportScreen(event: event, service: widget.services.reports),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (!draft) ...[
          AppCard(
            child: ListTile(
              leading: const Icon(Icons.how_to_reg_outlined),
              title: const Text('Katılımcılar ve yoklama'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _open(
                ParticipantsScreen(
                  event: event,
                  service: widget.services.registrations,
                  clock: widget.clock,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        AppCard(
          child: ListTile(
            leading: const Icon(Icons.checklist_rounded),
            title: const Text('Hazırlık görevleri'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _open(
              EventTasksScreen(event: event, services: widget.services),
            ),
          ),
        ),
      ],
    );
  }
}
