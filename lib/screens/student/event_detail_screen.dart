import 'package:flutter/material.dart';

import '../../models/campus_event.dart';
import '../../models/favorites.dart';
import '../../models/user_profile.dart';
import '../../models/weather.dart';
import '../../services/event_service.dart';
import '../../services/registration_service.dart';
import '../../services/weather_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../utils/campus_date.dart';
import '../../utils/campus_format.dart';
import '../../widgets/app_card.dart';
import '../../widgets/event_artwork.dart';
import '../../widgets/event_status_label.dart';
import '../../widgets/favorite_button.dart';
import 'registration_card.dart';

class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({
    required this.event,
    required this.clubName,
    required this.favorites,
    required this.now,
    this.profile,
    this.registrationService,
    this.eventService,
    this.weatherService,
    this.onSignIn,
    super.key,
  });

  final CampusEvent event;
  final String clubName;
  final Favorites favorites;
  final ValueNotifier<DateTime> now;
  final UserProfile? profile;
  // Misafirde "Kayıt ol" düğmesi giriş ister.
  final VoidCallback? onSignIn;
  final RegistrationService? registrationService;
  // Verilirse etkinlik canlı izlenir: iptal veya saat değişikliği hemen görünür.
  final EventService? eventService;
  // Testlerde sahte servis verilir; uygulamada boş bırakılır.
  final WeatherService? weatherService;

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

  // Tahmin yalnız yaklaşan ve açık havada yapılacak etkinlikte gösterilir.
  bool get _hasForecast =>
      event.outdoor &&
      event.status == EventStatus.published &&
      event.endsAt.isAfter(now.value) &&
      event.startsAt.difference(now.value).inDays < WeatherService.maxDaysAhead;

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
                    EventArtwork(
                      event.category,
                      imageUrl: event.imageUrl,
                      height: 200,
                    ),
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
                            label: '${event.type.label} · ${event.venue}',
                          ),
                          if (event.outdoor)
                            const _DetailRow(
                              icon: Icons.park_outlined,
                              title: 'Ortam',
                              label: 'Açık havada',
                            ),
                          if (_hasForecast)
                            _WeatherRow(
                              day: campusDay(event.startsAt),
                              service: screen.weatherService,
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
                          if (screen.onSignIn case final signIn?)
                            ValueListenableBuilder<DateTime>(
                              valueListenable: now,
                              builder: (context, time, _) => Padding(
                                padding: const EdgeInsets.only(top: 24),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: event.acceptsParticipation(time)
                                      ? AppButton(
                                          label: 'Kayıt ol',
                                          onPressed: signIn,
                                        )
                                      : const Text(
                                          'Bu etkinlik için katılım '
                                          'alınmıyor.',
                                          style: TextStyle(
                                            color: AppTheme.muted,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          if ((screen.registrationService, screen.profile)
                              case (final service?, final profile?))
                            Padding(
                              padding: const EdgeInsets.only(top: 24),
                              child: RegistrationCard(
                                event: event,
                                now: now,
                                profile: profile,
                                service: service,
                              ),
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

// Hava tahminini bir kez ister. Tahmin alınamazsa satır gösterilmez; etkinlik
// bilgileri bundan etkilenmez.
class _WeatherRow extends StatefulWidget {
  const _WeatherRow({required this.day, this.service});

  final DateTime day;
  final WeatherService? service;

  @override
  State<_WeatherRow> createState() => _WeatherRowState();
}

class _WeatherRowState extends State<_WeatherRow> {
  late final _service = widget.service ?? WeatherService();
  late Future<Weather> _weather = _service.fetch(widget.day);

  // Etkinliğin günü değişirse tahmin yeniden istenir.
  @override
  void didUpdateWidget(_WeatherRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.day != widget.day) _weather = _service.fetch(widget.day);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Weather>(
    future: _weather,
    builder: (context, snapshot) {
      if (snapshot.hasError) return const SizedBox.shrink();
      return _DetailRow(
        icon: Icons.wb_cloudy_outlined,
        title: 'Kütahya hava tahmini · Open-Meteo',
        label: snapshot.data?.summary ?? 'Yükleniyor…',
      );
    },
  );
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
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.navyTint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: AppTheme.navy),
          ),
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
