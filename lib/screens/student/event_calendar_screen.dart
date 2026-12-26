import 'package:flutter/material.dart';

import '../../data/student_data.dart';
import '../../models/campus_event.dart';
import '../../theme/app_theme.dart';
import '../../utils/campus_date.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/event_card.dart';
import '../../widgets/student_page.dart';

class EventCalendarScreen extends StatefulWidget {
  const EventCalendarScreen({
    required this.data,
    required this.now,
    required this.onEvent,
    super.key,
  });

  final StudentData data;
  final DateTime now;
  final ValueChanged<CampusEvent> onEvent;

  @override
  State<EventCalendarScreen> createState() => _EventCalendarScreenState();
}

class _EventCalendarScreenState extends State<EventCalendarScreen> {
  late DateTime _selected;
  bool _weekly = false;
  bool _registeredOnly = false;
  int _calendarReset = 0;

  DateTime get _today => campusDay(widget.now);
  DateTime get _firstDate => DateTime(_today.year - 1);
  DateTime get _lastDate => DateTime(_today.year + 2, 12, 31);

  @override
  void initState() {
    super.initState();
    _selected = _today;
    for (final event in widget.data.events) {
      if (event.status == EventStatus.published &&
          !event.hasEnded(widget.now) &&
          !campusDay(event.startsAt).isAfter(_lastDate)) {
        // Devam eden etkinlikte bugünü, gelecektekinde başlangıç gününü seç.
        _selected = event.isOngoing(widget.now)
            ? _today
            : campusDay(event.startsAt);
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final eligible = widget.data.events.where(
      (event) =>
          !_registeredOnly || widget.data.registeredEventIds.contains(event.id),
    );
    Iterable<CampusEvent> eventsOn(DateTime day) => eligible.where(
      (event) => eventOccursOn(event.startsAt, event.endsAt, day),
    );
    final events = eventsOn(_selected);
    final dayLabel = MaterialLocalizations.of(context)
        .formatFullDate(_selected);

    return StudentPage(
      title: 'Etkinlik takvimi',
      description: 'Bir gün seç ve kampüsteki programı gör.',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final calendar = AppCard(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ChoiceChip(
                        label: const Text('Ay'),
                        selected: !_weekly,
                        onSelected: (_) => setState(() => _weekly = false),
                      ),
                      ChoiceChip(
                        label: const Text('Hafta'),
                        selected: _weekly,
                        onSelected: (_) => setState(() => _weekly = true),
                      ),
                      TextButton(
                        onPressed: () => setState(() {
                          _selected = _today;
                          _calendarReset++;
                        }),
                        child: const Text('Bugün'),
                      ),
                    ],
                  ),
                  if (_weekly)
                    _WeekPicker(
                      selected: _selected,
                      firstDate: _firstDate,
                      lastDate: _lastDate,
                      hasEvents: (day) => eventsOn(day).isNotEmpty,
                      onChanged: (day) => setState(() => _selected = day),
                    )
                  else
                    CalendarDatePicker(
                      key: ValueKey(_calendarReset),
                      currentDate: _today,
                      initialDate: _selected,
                      firstDate: _firstDate,
                      lastDate: _lastDate,
                      onDateChanged: (day) => setState(() => _selected = day),
                    ),
                ],
              ),
            ),
          );
          final program = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeading(dayLabel),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: FilterChip(
                  label: const Text('Katılımlarım'),
                  selected: _registeredOnly,
                  onSelected: (only) => setState(() => _registeredOnly = only),
                ),
              ),
              const SizedBox(height: 12),
              if (events.isEmpty)
                EmptyState(
                  message: _registeredOnly
                      ? 'Bu gün için örnek katılımın yok.'
                      : 'Bu gün için etkinlik bulunmuyor.',
                  icon: Icons.event_busy_outlined,
                )
              else
                for (final event in events)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: EventCard(
                      event: event,
                      clubName: widget.data.clubName(event.clubId),
                      now: widget.now,
                      compact: true,
                      onTap: () => widget.onEvent(event),
                    ),
                  ),
            ],
          );

          if (constraints.maxWidth < 760) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [calendar, const SizedBox(height: 22), program],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 380, child: calendar),
              const SizedBox(width: 28),
              Expanded(child: program),
            ],
          );
        },
      ),
    );
  }
}

class _WeekPicker extends StatelessWidget {
  const _WeekPicker({
    required this.selected,
    required this.firstDate,
    required this.lastDate,
    required this.hasEvents,
    required this.onChanged,
  });

  final DateTime selected;
  final DateTime firstDate;
  final DateTime lastDate;
  final bool Function(DateTime) hasEvents;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final weekdays = MaterialLocalizations.of(context);
    final monday = shiftCalendarDay(
      selected,
      DateTime.monday - selected.weekday,
    );
    final previous = shiftCalendarDay(selected, -7);
    final next = shiftCalendarDay(selected, 7);
    final days = List.generate(7, (index) => shiftCalendarDay(monday, index));

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Önceki hafta',
              onPressed: previous.isBefore(firstDate)
                  ? null
                  : () => onChanged(previous),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                weekdays.formatMonthYear(selected),
                textAlign: TextAlign.center,
              ),
            ),
            IconButton(
              tooltip: 'Sonraki hafta',
              onPressed: next.isAfter(lastDate) ? null : () => onChanged(next),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final day in days)
              Expanded(
                child: _WeekDay(
                  day: day,
                  selected: selected,
                  hasEvent: hasEvents(day),
                  onChanged: onChanged,
                  firstDate: firstDate,
                  lastDate: lastDate,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _WeekDay extends StatelessWidget {
  const _WeekDay({
    required this.day,
    required this.selected,
    required this.hasEvent,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
  });

  final DateTime day;
  final DateTime selected;
  final bool hasEvent;
  final ValueChanged<DateTime> onChanged;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final active = DateUtils.isSameDay(day, selected);
    final enabled = !day.isBefore(firstDate) && !day.isAfter(lastDate);
    return Tooltip(
      message: localizations.formatFullDate(day),
      child: Semantics(
        selected: active,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: enabled ? () => onChanged(day) : null,
          child: Ink(
            decoration: BoxDecoration(
              color: active ? AppTheme.mutedGold : AppTheme.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Column(
                children: [
                  Text(localizations.narrowWeekdays[day.weekday % 7]),
                  const SizedBox(height: 4),
                  FittedBox(
                    child: Text(
                      '${day.day}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Icon(
                    Icons.circle,
                    size: 5,
                    color: hasEvent ? AppTheme.navy : Colors.transparent,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
