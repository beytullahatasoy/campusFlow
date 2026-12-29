import 'campus_event.dart';
import 'event_task.dart';
import 'membership.dart';
import 'registration.dart';

// Yönetim panelindeki sayılar. Ayrı bir sayaç saklanmaz; mevcut kayıtlardan
// her seferinde hesaplanır.
class ClubStats {
  ClubStats({
    required Iterable<Membership> memberships,
    required Iterable<CampusEvent> events,
    required Iterable<Registration> registrations,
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
       attended = registrations
           .where((item) => item.attendance == Attendance.present)
           .length,
       taskProgress = TaskProgress(tasks);

  final int members;
  final int totalEvents;
  final int publishedEvents;
  final int completedEvents;
  final int registrations;
  final int attended;
  final TaskProgress taskProgress;

  // Kayıt yoksa sıfıra bölme yapılmaz.
  int get attendancePercent =>
      registrations == 0 ? 0 : (attended * 100 / registrations).round();
}
