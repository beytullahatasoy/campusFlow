import '../utils/campus_format.dart';
import 'campus_event.dart';
import 'club_request.dart';
import 'event_task.dart';
import 'membership.dart';

enum NotificationKind { event, membership, task, request }

class AppNotification {
  const AppNotification({
    required this.kind,
    required this.title,
    required this.message,
    required this.time,
    this.event,
  });

  final NotificationKind kind;
  final String title;
  final String message;
  final DateTime time;
  final CampusEvent? event;
}

// Bildirimler ayrıca saklanmaz; mevcut kayıtlardan hesaplanır. Böylece sunucu
// kodu gerekmez. Yalnız uygulama açıkken görünür (telefona anlık bildirim yok).
List<AppNotification> buildNotifications({
  required DateTime now,
  required Iterable<CampusEvent> events,
  Set<String> registeredEventIds = const {},
  Set<String> followedClubIds = const {},
  Iterable<Membership> memberships = const [],
  Iterable<EventTask> tasks = const [],
  Iterable<Membership> applications = const [],
  ClubRequest? request,
  String Function(String clubId)? clubName,
}) {
  String club(String id) => clubName?.call(id) ?? 'Topluluk';
  final watched = {
    ...followedClubIds,
    for (final item in memberships)
      if (item.status == MembershipStatus.approved) item.clubId,
  };
  final result = <AppNotification>[];

  void add(
    NotificationKind kind,
    String title,
    String message,
    DateTime? time, [
    CampusEvent? event,
  ]) {
    if (time == null || time.isAfter(now)) return;
    result.add(
      AppNotification(
        kind: kind,
        title: title,
        message: message,
        time: time,
        event: event,
      ),
    );
  }

  for (final event in events) {
    final registered = registeredEventIds.contains(event.id);
    final interested = registered || watched.contains(event.clubId);
    if (!interested || event.hasEnded(now)) continue;
    if (event.status == EventStatus.cancelled) {
      add(
        NotificationKind.event,
        'Etkinlik iptal edildi',
        event.title,
        event.updatedAt,
        event,
      );
      continue;
    }
    if (event.status != EventStatus.published) continue;
    if (watched.contains(event.clubId)) {
      add(
        NotificationKind.event,
        'Yeni etkinlik · ${club(event.clubId)}',
        event.title,
        event.publishedAt,
        event,
      );
    }
    if (!registered) continue;
    final updated = event.updatedAt;
    final published = event.publishedAt;
    if (updated != null && published != null && updated.isAfter(published)) {
      add(
        NotificationKind.event,
        'Etkinlik bilgileri güncellendi',
        event.title,
        updated,
        event,
      );
    }
    // Başlamasına 24 saatten az kalan kayıtlı etkinlik.
    if (event.startsAt.isAfter(now)) {
      add(
        NotificationKind.event,
        'Etkinliğin yaklaşıyor',
        '${event.title} · ${campusDateTime(event.startsAt)}',
        event.startsAt.subtract(const Duration(hours: 24)),
        event,
      );
    }
  }

  for (final item in memberships) {
    final title = switch (item.status) {
      MembershipStatus.approved => 'Üyeliğin onaylandı',
      MembershipStatus.rejected => 'Üyelik başvurun reddedildi',
      MembershipStatus.removed => 'Üyeliğin sonlandırıldı',
      MembershipStatus.pending => null,
    };
    if (title != null) {
      add(
        NotificationKind.membership,
        title,
        club(item.clubId),
        item.updatedAt,
      );
    }
  }

  // Tamamlanan veya iptal edilen etkinliğin görevi artık yapılamaz.
  final closedEventIds = {
    for (final event in events)
      if (event.isClosed) event.id,
  };
  for (final task in tasks) {
    if (task.status != TaskStatus.done &&
        !closedEventIds.contains(task.eventId)) {
      add(
        NotificationKind.task,
        'Sana görev atandı',
        task.title,
        task.assignedAt,
      );
    }
  }

  // Başkana: yönettiği topluluğa gelen üyelik başvuruları.
  for (final item in applications) {
    if (item.status == MembershipStatus.pending) {
      add(
        NotificationKind.membership,
        'Yeni üyelik başvurusu',
        '${item.displayName} · ${club(item.clubId)}',
        item.updatedAt ?? item.createdAt,
      );
    }
  }

  if (request != null && request.status != RequestStatus.pending) {
    add(
      NotificationKind.request,
      request.status == RequestStatus.approved
          ? 'Başkanlık başvurun onaylandı'
          : 'Başkanlık başvurun reddedildi',
      request.status == RequestStatus.approved
          ? request.clubName
          : request.rejectReason,
      request.decidedAt,
    );
  }

  return result..sort((a, b) => b.time.compareTo(a.time));
}
