import 'package:flutter/material.dart';

import '../../models/campus_event.dart';
import '../../models/favorites.dart';
import '../../services/event_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/campus_date.dart';
import '../../utils/campus_format.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/event_artwork.dart';
import '../../widgets/event_status_label.dart';
import '../../widgets/favorite_button.dart';
import 'participation_form_screen.dart';

class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({
    required this.event,
    required this.clubName,
    required this.favorites,
    required this.now,
    this.participantName,
    this.eventService,
    super.key,
  });

  final CampusEvent event;
  final String clubName;
  final Favorites favorites;
  final ValueNotifier<DateTime> now;
  final String? participantName;
  // Verilirse etkinlik canlı izlenir: iptal veya saat değişikliği hemen görünür.
  final EventService? eventService;

  @override
  Widget build(BuildContext context) {
    final service = eventService;
    if (service == null) return _EventDetail(this, event);
    return _LiveEventDetail(this, service);
  }
}

class _LiveEventDetail extends StatefulWidget {
  const _LiveEventDetail(this.screen, this.service);

  final EventDetailScreen screen;
  final EventService service;

  @override
  State<_LiveEventDetail> createState() => _LiveEventDetailState();
}

class _LiveEventDetailState extends State<_LiveEventDetail> {
  late final _stream = widget.service.watchEvent(widget.screen.event.id);

  @override
  Widget build(BuildContext context) => StreamBuilder<CampusEvent?>(
    stream: _stream,
    builder: (context, snapshot) =>
        _EventDetail(widget.screen, snapshot.data ?? widget.screen.event),
  );
}

class _EventDetail extends StatelessWidget {
  const _EventDetail(this.screen, this.event);

  final EventDetailScreen screen;
  final CampusEvent event;

  String get clubName => screen.clubName;
  Favorites get favorites => screen.favorites;
  ValueNotifier<DateTime> get now => screen.now;
  String? get participantName => screen.participantName;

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
    final sameDay = eventStartsOn(event.endsAt, campusDay(event.startsAt));
    final start = campusClock(event.startsAt);
    final end = campusClock(event.endsAt);
    final range = sameDay
        ? '$start–$end'
        : '$start – ${localizations.formatFullDate(campusDay(event.endsAt))} '
              '$end';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Etkinlik detayı'),
        actions: [
          FavoriteButton(favorites: favorites, eventId: event.id),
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
                            style: theme.textTheme.headlineSmall?.copyWith(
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
                            title: 'Tarih',
                            label: date,
                          ),
                          _DetailRow(
                            icon: Icons.schedule,
                            title: 'Saat',
                            label: range,
                          ),
                          _DetailRow(
                            icon: event.type == EventType.online
                                ? Icons.videocam_outlined
                                : Icons.place_outlined,
                            title: 'Konum',
                            label: event.type == EventType.online
                                ? '${event.type.label} · ${event.venue}'
                                : '${event.type.label} · ${event.venue}',
                          ),
                          if (event.speaker case final speaker?)
                            _DetailRow(
                              icon: Icons.mic_none,
                              title: 'Konuşmacı',
                              label: speaker,
                            ),
                          const SizedBox(height: 16),
                          Text(
                            'Etkinlik hakkında',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppTheme.navy,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            event.description,
                            style: theme.textTheme.bodyLarge,
                          ),
                          ValueListenableBuilder<DateTime>(
                            valueListenable: now,
                            builder: (context, time, _) {
                              if (!event.acceptsParticipation(time)) {
                                // Düğmenin neden olmadığı açıkça yazılır.
                                return const Padding(
                                  padding: EdgeInsets.only(top: 20),
                                  child: Text(
                                    'Bu etkinlik için katılım alınmıyor.',
                                    style: TextStyle(color: AppTheme.muted),
                                  ),
                                );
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
  const _DetailRow({
    required this.icon,
    required this.title,
    required this.label,
  });

  final IconData icon;
  final String title;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppTheme.navy),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: AppTheme.muted, fontSize: 12),
                ),
                Text(label),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
