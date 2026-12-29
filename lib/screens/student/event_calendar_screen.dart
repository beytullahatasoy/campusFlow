import 'package:flutter/material.dart';

import '../../data/student_data.dart';
import '../../models/campus_event.dart';
import '../../models/favorites.dart';
import '../../theme/app_theme.dart';
import '../../utils/campus_date.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/event_card.dart';
import '../../widgets/live_data.dart';
import '../../widgets/student_page.dart';

class EventCalendarScreen extends StatefulWidget {
  const EventCalendarScreen({
    required this.data,
    required this.now,
    required this.onEvent,
    required this.favorites,
    this.watchPlans,
    this.onPlan,
    super.key,
  });

  final StudentData data;
  final DateTime now;
  final ValueChanged<CampusEvent> onEvent;
  final Favorites favorites;
  // Yöneticiye özel: topluluğun planlarını (taslaklar dahil) dinler ve açar.
  final Stream<List<CampusEvent>> Function(List<String> clubIds)? watchPlans;
  final ValueChanged<CampusEvent>? onPlan;

  @override
  State<EventCalendarScreen> createState() => _EventCalendarScreenState();
}

class _EventCalendarScreenState extends State<EventCalendarScreen> {
  late DateTime _selected;
  bool _weekly = false;
  bool _registeredOnly = false;
  bool _plansOnly = false;

  List<String> get _managedClubIds => [
    for (final club in widget.data.clubs)
      if (club.adminUids.contains(widget.data.profile.uid)) club.id,
  ];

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
    final watch = widget.watchPlans;
    final clubIds = _managedClubIds;
    if (!_plansOnly || watch == null || clubIds.isEmpty) {
      return _calendar(context, widget.data.events, widget.onEvent);
    }
    return LiveData<List<CampusEvent>>(
      key: ValueKey(clubIds.join(',')),
      open: () => watch(clubIds),
      builder: (context, plans) =>
          _calendar(context, plans, widget.onPlan ?? widget.onEvent),
    );
  }

  Widget _calendar(
    BuildContext context,
    List<CampusEvent> source,
    ValueChanged<CampusEvent> onTap,
  ) {
    final eligible = source.where(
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
                        onPressed: () => setState(() => _selected = _today),
                        child: const Text('Bugün'),
                      ),
                    ],
                  ),
                  _DayPicker(
                    weekly: _weekly,
                    selected: _selected,
                    today: _today,
                    firstDate: _firstDate,
                    lastDate: _lastDate,
                    hasEvents: (day) => eventsOn(day).isNotEmpty,
                    onChanged: (day) => setState(() => _selected = day),
                  ),
                  const Text(
                    'Nokta olan günlerde etkinlik var.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.muted, fontSize: 12),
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
              Wrap(
                spacing: 8,
                children: [
                  // Misafirin katılımı olmaz.
                  if (widget.data.profile.uid.isNotEmpty)
                    FilterChip(
                      label: const Text('Katılımlarım'),
                      selected: _registeredOnly,
                      onSelected: (only) => setState(() {
                        _registeredOnly = only;
                        _plansOnly = false;
                      }),
                    ),
                  if (widget.watchPlans != null && _managedClubIds.isNotEmpty)
                    FilterChip(
                      label: const Text('Topluluğum'),
                      selected: _plansOnly,
                      onSelected: (only) => setState(() {
                        _plansOnly = only;
                        _registeredOnly = false;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (events.isEmpty)
                EmptyState(
                  message: _registeredOnly
                      ? 'Bu gün için katılımın yok.'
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
                      favorites: widget.favorites,
                      compact: true,
                      onTap: () => onTap(event),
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

// Ay veya hafta görünümü. İkisi de 7 günlük satırlardan oluşur; etkinlik
// bulunan günlerin altında nokta çıkar.
class _DayPicker extends StatelessWidget {
  const _DayPicker({
    required this.weekly,
    required this.selected,
    required this.today,
    required this.firstDate,
    required this.lastDate,
    required this.hasEvents,
    required this.onChanged,
  });

  final bool weekly;
  final DateTime selected;
  final DateTime today;
  final DateTime firstDate;
  final DateTime lastDate;
  final bool Function(DateTime) hasEvents;
  final ValueChanged<DateTime> onChanged;

  // Bir önceki veya sonraki haftaya/aya geçildiğinde seçilecek gün.
  DateTime _move(int step) {
    if (weekly) return shiftCalendarDay(selected, 7 * step);
    // Hedef ay daha kısaysa ayın son günü seçilir (31 Ocak → 28 Şubat).
    final month = DateTime(selected.year, selected.month + step);
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    return DateTime(month.year, month.month, selected.day.clamp(1, days));
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final monthStart = DateTime(selected.year, selected.month);
    final first = weekly ? selected : monthStart;
    final monday = shiftCalendarDay(first, DateTime.monday - first.weekday);
    final weeks = weekly
        ? 1
        : ((monthStart.weekday - 1) +
                  DateUtils.getDaysInMonth(selected.year, selected.month) +
                  6) ~/
              7;
    final previous = _move(-1);
    final next = _move(1);
    final unit = weekly ? 'hafta' : 'ay';

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Önceki $unit',
              onPressed: previous.isBefore(firstDate)
                  ? null
                  : () => onChanged(previous),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                localizations.formatMonthYear(selected),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            IconButton(
              tooltip: 'Sonraki $unit',
              onPressed: next.isAfter(lastDate) ? null : () => onChanged(next),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: ExcludeSemantics(
                  child: Text(
                    localizations.narrowWeekdays[(i + 1) % 7],
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppTheme.muted),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var week = 0; week < weeks; week++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(child: _day(shiftCalendarDay(monday, week * 7 + i))),
            ],
          ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _day(DateTime day) {
    // Ay görünümünde komşu ayların günleri boş bırakılır.
    if (!weekly && day.month != selected.month) return const SizedBox.shrink();
    final enabled = !day.isBefore(firstDate) && !day.isAfter(lastDate);
    return _Day(
      day: day,
      selected: DateUtils.isSameDay(day, selected),
      isToday: DateUtils.isSameDay(day, today),
      hasEvent: hasEvents(day),
      onTap: enabled ? () => onChanged(day) : null,
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.selected,
    required this.isToday,
    required this.hasEvent,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final bool isToday;
  final bool hasEvent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(context).formatFullDate(day);
    final color = selected ? AppTheme.white : AppTheme.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: hasEvent ? '$date, etkinlik var' : date,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Ink(
            height: 46,
            decoration: BoxDecoration(
              color: selected
                  ? AppTheme.navy
                  : hasEvent
                  ? AppTheme.mutedGold
                  : null,
              borderRadius: BorderRadius.circular(10),
              border: isToday
                  ? Border.all(color: AppTheme.red, width: 2)
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${day.day}',
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.4),
                    style: TextStyle(color: color, fontWeight: FontWeight.w700),
                  ),
                ),
                Icon(
                  Icons.circle,
                  size: 6,
                  color: hasEvent ? color : Colors.transparent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
