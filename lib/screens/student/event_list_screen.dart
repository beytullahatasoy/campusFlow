import 'package:flutter/material.dart';

import '../../data/sample_events.dart';
import '../../models/campus_event.dart';
import '../../theme/app_theme.dart';
import '../../widgets/event_card.dart';
import 'event_detail_screen.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  EventCategory? _category;

  void _openEvent(CampusEvent event) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => EventDetailScreen(event: event)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final events = sampleEvents.where(
      (event) => _category == null || event.category == _category,
    );

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1168),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final columns = width >= 940 ? 3 : (width >= 580 ? 2 : 1);
                    const gap = 16.0;
                    final cardWidth = (width - gap * (columns - 1)) / columns;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _BrandHeader(),
                        const SizedBox(height: 24),
                        _CampusBanner(wide: width >= 700),
                        const SizedBox(height: 32),
                        Text(
                          'Örnek etkinlikler',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: AppTheme.navy,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _filterChip(null, 'Tümü'),
                            for (final category in EventCategory.values)
                              _filterChip(category, category.label),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            for (final event in events)
                              SizedBox(
                                width: cardWidth,
                                child: EventCard(
                                  event: event,
                                  onTap: () => _openEvent(event),
                                ),
                              ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterChip(EventCategory? category, String label) {
    final selected = _category == category;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppTheme.navy,
      backgroundColor: AppTheme.white,
      checkmarkColor: AppTheme.white,
      labelStyle: TextStyle(color: selected ? AppTheme.white : AppTheme.navy),
      side: const BorderSide(color: AppTheme.border),
      onSelected: (_) => setState(() => _category = category),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppTheme.navy,
            borderRadius: BorderRadius.circular(AppTheme.controlRadius),
          ),
          child: const Padding(
            padding: EdgeInsets.all(10),
            child: Icon(Icons.school_outlined, color: AppTheme.gold),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            'CampusFlow',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

class _CampusBanner extends StatelessWidget {
  const _CampusBanner({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ColoredBox(
        color: AppTheme.navy,
        child: Stack(
          children: [
            if (wide)
              Positioned(
                right: -24,
                top: -100,
                bottom: -100,
                width: 340,
                child: ExcludeSemantics(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      for (final size in [320.0, 248.0, 176.0])
                        Container(
                          width: size,
                          height: size,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppTheme.gold.withValues(alpha: 0.32),
                            ),
                          ),
                        ),
                      Container(
                        width: 114,
                        height: 114,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF303D70),
                        ),
                        child: const Icon(
                          Icons.explore_outlined,
                          size: 68,
                          color: AppTheme.gold,
                        ),
                      ),
                      const Align(
                        alignment: Alignment(0.62, -0.29),
                        child: Icon(
                          Icons.circle,
                          size: 16,
                          color: AppTheme.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                wide ? 40 : 24,
                32,
                wide ? 318 : 24,
                34,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Kütahya Dumlupınar Üniversitesi',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppTheme.mutedGold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 11),
                  Text(
                    'Kampüsü keşfet',
                    style:
                        (wide
                                ? Theme.of(context).textTheme.displaySmall
                                : Theme.of(context).textTheme.headlineLarge)
                            ?.copyWith(
                              color: AppTheme.white,
                              fontWeight: FontWeight.w800,
                            ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'DPÜ öğrenci topluluklarının atölyelerine, kültür ve spor buluşmalarına göz at.',
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: const Color(0xFFE1E6FA)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
