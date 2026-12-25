// Display and calendar filtering use the campus's UTC+3 clock, regardless
// of the device's local time zone.
DateTime campusTime(DateTime instant) =>
    instant.toUtc().add(const Duration(hours: 3));

DateTime campusDay(DateTime instant) {
  final time = campusTime(instant);
  return DateTime(time.year, time.month, time.day);
}

bool eventStartsOn(DateTime startsAt, DateTime day) {
  final startDay = campusDay(startsAt);
  return startDay.year == day.year &&
      startDay.month == day.month &&
      startDay.day == day.day;
}

bool eventOccursOn(DateTime startsAt, DateTime endsAt, DateTime day) {
  final dayStart = DateTime.utc(day.year, day.month, day.day, -3);
  final nextDayStart = dayStart.add(const Duration(days: 1));
  return startsAt.isBefore(nextDayStart) && endsAt.isAfter(dayStart);
}

DateTime shiftCalendarDay(DateTime day, int count) =>
    DateTime(day.year, day.month, day.day + count);
