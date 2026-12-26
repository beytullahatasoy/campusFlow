import 'package:flutter/material.dart';

import '../../models/campus_event.dart';
import '../../theme/app_theme.dart';
import '../../utils/campus_date.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/event_artwork.dart';
import '../../widgets/event_status_label.dart';
import 'participation_form_screen.dart';

class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({
    required this.event,
    required this.clubName,
    required this.favorites,
    required this.onToggleFavorite,
    required this.now,
    this.participantName,
    super.key,
  });

  final CampusEvent event;
  final String clubName;
  final ValueNotifier<Set<String>> favorites;
  final VoidCallback onToggleFavorite;
  final ValueNotifier<DateTime> now;
  final String? participantName;

  Future<void> _openForm(BuildContext context) async {
    final validated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            ParticipationFormScreen(event: event, initialName: participantName),
      ),
    );
    if (!context.mounted || validated != true) return;

    // Form açıkken etkinlik başlamış olabilir.
    final open = event.acceptsParticipation(now.value);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          open
              ? 'Örnek form doğrulandı. Bilgiler gönderilmedi.'
              : 'Etkinlik başladığı için katılım alınmıyor.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = MaterialLocalizations.of(context);
    final date = localizations.formatFullDate(campusDay(event.startsAt));
    String time(DateTime instant) => localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(campusTime(instant)),
      alwaysUse24HourFormat: true,
    );
    final range = eventStartsOn(event.endsAt, campusDay(event.startsAt))
        ? '$date · ${time(event.startsAt)}–${time(event.endsAt)}'
        : '$date · ${time(event.startsAt)} – '
              '${localizations.formatFullDate(campusDay(event.endsAt))} · ${time(event.endsAt)}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Etkinlik detayı'),
        actions: [
          ValueListenableBuilder<Set<String>>(
            valueListenable: favorites,
            builder: (context, ids, child) {
              final saved = ids.contains(event.id);
              return IconButton(
                tooltip: saved ? 'Favorilerden çıkar' : 'Favorilere ekle',
                onPressed: onToggleFavorite,
                icon: Icon(
                  saved ? Icons.bookmark : Icons.bookmark_border,
                  color: AppTheme.navy,
                ),
              );
            },
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    EventArtwork(event.category, height: 160),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            EventCategory.labelOf(event.category),
                            style: const TextStyle(
                              color: AppTheme.red,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            event.title,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: AppTheme.navy,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(clubName, style: theme.textTheme.bodyLarge),
                          const SizedBox(height: 14),
                          ValueListenableBuilder<DateTime>(
                            valueListenable: now,
                            builder: (context, time, _) =>
                                EventStatusLabel(event: event, now: time),
                          ),
                          const SizedBox(height: 24),
                          _DetailRow(
                            icon: Icons.calendar_today_outlined,
                            label: range,
                          ),
                          const SizedBox(height: 12),
                          _DetailRow(
                            icon: event.type == EventType.online
                                ? Icons.videocam_outlined
                                : Icons.place_outlined,
                            label: event.type == EventType.online
                                ? '${event.type.label} · Örnek bağlantı: ${event.venue}'
                                : '${event.type.label} · ${event.venue}',
                          ),
                          if (event.speaker case final speaker?) ...[
                            const SizedBox(height: 12),
                            _DetailRow(icon: Icons.mic_none, label: speaker),
                          ],
                          const SizedBox(height: 24),
                          Text(
                            event.description,
                            style: theme.textTheme.bodyLarge,
                          ),
                          ValueListenableBuilder<DateTime>(
                            valueListenable: now,
                            builder: (context, time, _) {
                              if (!event.acceptsParticipation(time)) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 24),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: AppButton(
                                    label: 'Örnek katılım formu',
                                    onPressed: () => _openForm(context),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppTheme.navy),
        const SizedBox(width: 10),
        Expanded(child: Text(label)),
      ],
    );
  }
}
