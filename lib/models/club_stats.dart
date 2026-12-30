import 'campus_event.dart';
import 'event_task.dart';
import 'membership.dart';
import 'registration.dart';

// Yönetim panelindeki sayılar. Ayrı bir sayaç saklanmaz; mevcut kayıtlardan
// her seferinde hesaplanır.
class ClubStats {
  factory ClubStats({
    required Iterable<Membership> memberships,
    required Iterable<CampusEvent> events,
    required Iterable<Registration> registrations,
    required Iterable<EventTask> tasks,
  }) {
    // Katılım yalnız tamamlanan etkinliklerde kesinleşir; gelecek, süren ve
    // iptal edilen etkinliklerin kayıtları yüzdeyi düşürmemelidir.
    final completedIds = {
      for (final event in events)
        if (event.status == EventStatus.completed) event.id,
    };
    return ClubStats._(
      memberships: memberships,
      events: events,
      registrations: registrations,
      completed: registrations.where(
        (item) => completedIds.contains(item.eventId),
      ),
      tasks: tasks,
    );
  }

  ClubStats._({
    required Iterable<Membership> memberships,
    required Iterable<CampusEvent> events,
    required Iterable<Registration> registrations,
    required Iterable<Registration> completed,
    required Iterable<EventTask> tasks,
  }) : members = memberships
           .where((item) => item.status == MembershipStatus.approved)
           .length,
       totalEvents = events.length,
       publishedEvents = events
           .where((event) => event.status == EventStatus.published)
           .length,
       completedEvents = events
           .where((event) => event.status == EventStatus.completed)
           .length,
       registrations = registrations.length,
       completedRegistrations = completed.length,
       attended = completed
           .where((item) => item.attendance == Attendance.present)
           .length,
       taskProgress = TaskProgress(tasks);

  final int members;
  final int totalEvents;
  final int publishedEvents;
  final int completedEvents;
  final int registrations;
  // Tamamlanan etkinliklerdeki kayıt ve "katıldı" sayısı.
  final int completedRegistrations;
  final int attended;
  final TaskProgress taskProgress;

  // Kayıt yoksa sıfıra bölme yapılmaz.
  int get attendancePercent => completedRegistrations == 0
      ? 0
      : (attended * 100 / completedRegistrations).round();
}
