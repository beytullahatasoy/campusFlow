import 'package:flutter/material.dart';

import '../../models/campus_event.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/event_artwork.dart';
import 'participation_form_screen.dart';

class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({required this.event, super.key});

  final CampusEvent event;

  Future<void> _openForm(BuildContext context) async {
    final validated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ParticipationFormScreen(event: event)),
    );
    if (!context.mounted || validated != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Örnek form doğrulandı. Bilgiler gönderilmedi.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = MaterialLocalizations.of(context);
    final date = localizations.formatFullDate(event.startsAt);
    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(event.startsAt),
      alwaysUse24HourFormat: true,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Etkinlik detayı')),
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
                            event.category.label,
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
                          Text(event.club, style: theme.textTheme.bodyLarge),
                          const SizedBox(height: 24),
                          _DetailRow(
                            icon: Icons.calendar_today_outlined,
                            label: '$date · $time',
                          ),
                          const SizedBox(height: 12),
                          _DetailRow(
                            icon: Icons.place_outlined,
                            label: event.venue,
                          ),
                          const SizedBox(height: 24),
                          Text(
                            event.description,
                            style: theme.textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 24),
                          AppButton(
                            label: 'Örnek katılım formu',
                            onPressed: () => _openForm(context),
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
