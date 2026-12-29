import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/student_data.dart';
import '../models/app_notification.dart';
import '../models/club_request.dart';
import '../models/event_task.dart';
import '../models/membership.dart';
import 'campus_services.dart';

// Bildirimleri oluşturan kayıtları dinler. Değişiklik olunca zil simgesi ve
// bildirim listesi yeniden çizilir.
class NotificationCenter extends ChangeNotifier {
  NotificationCenter({required this.services, required this.data}) {
    final uid = data.profile.uid;
    _listen(services.follows.watch(uid), (value) => _follows = value);
    _listen(services.follows.watchSeenAt(uid), (value) => _seenAt = value);
    _listen(services.requests.watchMine(uid), (value) => _request = value);
    _listen(services.memberships.watchForUser(uid), (value) {
      _memberships = value;
      _watchTasks(uid);
    });
    update(data);
  }

  final CampusServices services;
  StudentData data;

  final _subscriptions = <StreamSubscription<Object?>>[];
  // Topluluk kimliğine göre açılan dinlemeler.
  final _taskSubscriptions = <String, StreamSubscription<Object?>>{};
  final _applicationSubscriptions = <String, StreamSubscription<Object?>>{};
  final _tasks = <String, List<EventTask>>{};
  final _applications = <String, List<Membership>>{};
  Set<String> _follows = const {};
  List<Membership> _memberships = const [];
  ClubRequest? _request;
  DateTime? _seenAt;

  StreamSubscription<T> _listen<T>(Stream<T> stream, void Function(T) save) {
    final subscription = stream.listen(
      (value) {
        save(value);
        notifyListeners();
      },
      // Bir kaynak okunamazsa diğer bildirimler gösterilmeye devam eder.
      onError: (Object error) => debugPrint('Bildirim okunamadı: $error'),
    );
    _subscriptions.add(subscription);
    return subscription;
  }

  // Görevler yalnız onaylı üyeliklerde sorgulanır.
  void _watchTasks(String uid) {
    final clubs = {
      for (final item in _memberships)
        if (item.status == MembershipStatus.approved) item.clubId,
    };
    _sync(clubs, _taskSubscriptions, _tasks, (clubId) {
      return _listen<List<EventTask>>(
        services.tasks.watchAssigned(clubId, uid),
        (value) => _tasks[clubId] = value,
      );
    });
  }

  void _sync<T>(
    Set<String> wanted,
    Map<String, StreamSubscription<Object?>> open,
    Map<String, T> values,
    StreamSubscription<Object?> Function(String) start,
  ) {
    for (final id in open.keys.toList()) {
      if (!wanted.contains(id)) {
        open.remove(id)!.cancel();
        values.remove(id);
      }
    }
    for (final id in wanted) {
      open.putIfAbsent(id, () => start(id));
    }
  }

  // Etkinlik, kayıt veya topluluk listesi değişince çağrılır.
  void update(StudentData next) {
    data = next;
    final managed = {
      for (final club in data.clubs)
        if (club.adminUids.contains(data.profile.uid)) club.id,
    };
    _sync(managed, _applicationSubscriptions, _applications, (clubId) {
      return _listen<List<Membership>>(
        services.memberships.watchForClub(clubId),
        (value) => _applications[clubId] = value,
      );
    });
    notifyListeners();
  }

  List<AppNotification> items(DateTime now) => buildNotifications(
    now: now,
    events: data.events,
    registeredEventIds: data.registeredEventIds,
    followedClubIds: _follows,
    memberships: _memberships,
    tasks: _tasks.values.expand((list) => list),
    applications: _applications.values.expand((list) => list),
    request: _request,
    clubName: data.clubName,
  );

  bool isUnread(AppNotification item) =>
      _seenAt == null || item.time.isAfter(_seenAt!);

  int unreadCount(DateTime now) => items(now).where(isUnread).length;

  Future<void> markSeen() => services.follows.markSeen(data.profile.uid);

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}
