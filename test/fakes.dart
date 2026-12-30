import 'dart:async';

import 'package:campus_flow/data/sample_clubs.dart';
import 'package:campus_flow/data/sample_events.dart';
import 'package:campus_flow/models/campus_event.dart';
import 'package:campus_flow/models/club.dart';
import 'package:campus_flow/models/club_request.dart';
import 'package:campus_flow/models/event_report.dart';
import 'package:campus_flow/models/event_task.dart';
import 'package:campus_flow/models/membership.dart';
import 'package:campus_flow/models/registration.dart';
import 'package:campus_flow/models/user_profile.dart';
import 'package:campus_flow/services/auth_service.dart';
import 'package:campus_flow/services/club_request_service.dart';
import 'package:campus_flow/services/club_service.dart';
import 'package:campus_flow/services/event_service.dart';
import 'package:campus_flow/services/favorite_service.dart';
import 'package:campus_flow/services/follow_service.dart';
import 'package:campus_flow/services/membership_service.dart';
import 'package:campus_flow/services/profile_service.dart';
import 'package:campus_flow/services/registration_service.dart';
import 'package:campus_flow/services/report_service.dart';
import 'package:campus_flow/services/task_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FakeClubService implements ClubService {
  FakeClubService([Iterable<Club>? clubs])
    : _clubs = List.of(clubs ?? sampleClubs());

  final List<Club> _clubs;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<List<Club>> watchAll() async* {
    yield List.of(_clubs);
    yield* _changes.stream.map((_) => List.of(_clubs));
  }

  @override
  Stream<Club?> watchClub(String clubId) => watchAll().map(
    (clubs) => clubs.where((club) => club.id == clubId).firstOrNull,
  );

  @override
  Future<void> updateProfile(
    String clubId, {
    required String description,
    required String contact,
  }) async {
    final index = _clubs.indexWhere((club) => club.id == clubId);
    _clubs[index] = Club.fromMap(clubId, {
      ..._clubs[index].toMap(),
      'description': description,
      'contact': contact,
    });
    _changes.add(null);
  }
}

class FakeMembershipService implements MembershipService {
  final _items = <String, Membership>{};
  final _changes = StreamController<void>.broadcast();

  Stream<List<Membership>> _watch(bool Function(Membership) matches) async* {
    yield _items.values.where(matches).toList();
    yield* _changes.stream.map((_) => _items.values.where(matches).toList());
  }

  @override
  Stream<List<Membership>> watchForUser(String uid) =>
      _watch((item) => item.userId == uid);

  @override
  Stream<List<Membership>> watchForClub(String clubId) =>
      _watch((item) => item.clubId == clubId);

  @override
  Future<void> apply({
    required String clubId,
    required String userId,
    required String displayName,
  }) async {
    _items[Membership.documentId(clubId, userId)] = Membership(
      clubId: clubId,
      userId: userId,
      displayName: displayName,
      status: MembershipStatus.pending,
      createdAt: DateTime.utc(2027),
    );
    _changes.add(null);
  }

  @override
  Future<void> changeStatus(
    Membership membership,
    MembershipStatus status,
  ) async {
    _items[Membership.documentId(
      membership.clubId,
      membership.userId,
    )] = Membership(
      clubId: membership.clubId,
      userId: membership.userId,
      displayName: membership.displayName,
      status: status,
      createdAt: membership.createdAt,
      updatedAt: DateTime.utc(2027),
    );
    _changes.add(null);
  }
}

class FakeEventService implements EventService {
  FakeEventService([Iterable<CampusEvent>? events])
    : items = List.of(events ?? sampleEvents(DateTime.utc(2027, 3, 11, 12)));

  final List<CampusEvent> items;
  final _changes = StreamController<void>.broadcast();
  int _nextId = 0;

  Stream<List<CampusEvent>> _watch(bool Function(CampusEvent) matches) async* {
    yield items.where(matches).toList();
    yield* _changes.stream.map((_) => items.where(matches).toList());
  }

  @override
  Stream<List<CampusEvent>> watchPublic() =>
      _watch((event) => event.status != EventStatus.draft);

  @override
  Stream<List<CampusEvent>> watchForClub(String clubId) =>
      _watch((event) => event.clubId == clubId);

  @override
  Stream<List<CampusEvent>> watchForClubs(List<String> clubIds) =>
      _watch((event) => clubIds.contains(event.clubId));

  @override
  Stream<CampusEvent?> watchEvent(String eventId) =>
      _watch((event) => event.id == eventId).map((list) => list.firstOrNull);

  void _put(String id, Map<String, Object?> changes, CampusEvent base) {
    final event = CampusEvent.fromMap(id, {...base.toMap(), ...changes});
    final index = items.indexWhere((item) => item.id == id);
    index < 0 ? items.add(event) : items[index] = event;
    _changes.add(null);
  }

  CampusEvent _find(String id) => items.firstWhere((event) => event.id == id);

  @override
  Future<void> create(CampusEvent event) async =>
      _put('yeni-${_nextId++}', {'status': 'draft'}, event);

  @override
  Future<void> update(CampusEvent event) async => _put(event.id, {}, event);

  @override
  Future<void> changeStatus(String eventId, EventStatus status) async =>
      _put(eventId, {'status': status.name}, _find(eventId));

  @override
  Future<void> delete(String eventId) async {
    items.removeWhere((event) => event.id == eventId);
    _changes.add(null);
  }
}

class FakeFavoriteService implements FavoriteService {
  final _items = <String, Set<String>>{};
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<Set<String>> watch(String uid) async* {
    yield {...?_items[uid]};
    yield* _changes.stream.map((_) => {...?_items[uid]});
  }

  @override
  Future<void> add(String uid, String eventId) async {
    (_items[uid] ??= {}).add(eventId);
    _changes.add(null);
  }

  @override
  Future<void> remove(String uid, String eventId) async {
    _items[uid]?.remove(eventId);
    _changes.add(null);
  }
}

class FakeTaskService implements TaskService {
  final items = <EventTask>[];
  final _changes = StreamController<void>.broadcast();
  int _nextId = 0;

  Stream<List<EventTask>> _watch(bool Function(EventTask) matches) async* {
    yield items.where(matches).toList();
    yield* _changes.stream.map((_) => items.where(matches).toList());
  }

  @override
  Stream<List<EventTask>> watchForClub(String clubId) =>
      _watch((task) => task.clubId == clubId);

  @override
  Stream<List<EventTask>> watchForEvent(String clubId, String eventId) =>
      _watch((task) => task.clubId == clubId && task.eventId == eventId);

  @override
  Stream<List<EventTask>> watchAssigned(String clubId, String uid) =>
      _watch((task) => task.clubId == clubId && task.assignedTo == uid);

  @override
  String newId() => 'gorev-${_nextId++}';

  @override
  Future<void> create(EventTask task) => save(task);

  @override
  Future<void> save(EventTask task) async {
    final id = task.id.isEmpty ? 'gorev-${_nextId++}' : task.id;
    final saved = EventTask.fromMap(id, task.toMap());
    final index = items.indexWhere((item) => item.id == id);
    index < 0 ? items.add(saved) : items[index] = saved;
    _changes.add(null);
  }

  @override
  Future<void> changeStatus(String taskId, TaskStatus status) async {
    final task = items.firstWhere((item) => item.id == taskId);
    await save(
      EventTask.fromMap(taskId, {...task.toMap(), 'status': status.name}),
    );
  }

  @override
  Future<void> delete(String taskId) async {
    items.removeWhere((task) => task.id == taskId);
    _changes.add(null);
  }
}

class FakeRegistrationService implements RegistrationService {
  final _items = <String, Registration>{};
  final _changes = StreamController<void>.broadcast();

  List<Registration> get items => _items.values.toList();

  Stream<List<Registration>> _watch(bool Function(Registration) test) async* {
    yield items.where(test).toList();
    yield* _changes.stream.map((_) => items.where(test).toList());
  }

  @override
  Stream<List<Registration>> watchForUser(String uid) =>
      _watch((item) => item.userId == uid);

  @override
  Stream<List<Registration>> watchForClub(String clubId) =>
      _watch((item) => item.clubId == clubId);

  @override
  Stream<List<Registration>> watchForEvent(String clubId, String eventId) =>
      _watch((item) => item.clubId == clubId && item.eventId == eventId);

  @override
  Future<void> register({
    required String eventId,
    required String clubId,
    required String userId,
    required String displayName,
  }) async {
    _items[Registration.documentId(eventId, userId)] = Registration(
      eventId: eventId,
      clubId: clubId,
      userId: userId,
      displayName: displayName,
    );
    _changes.add(null);
  }

  @override
  Future<void> cancel(String eventId, String userId) async {
    _items.remove(Registration.documentId(eventId, userId));
    _changes.add(null);
  }

  @override
  Future<void> setAttendance(Registration item, Attendance attendance) async {
    _items[Registration.documentId(item.eventId, item.userId)] =
        Registration.fromMap({...item.toMap(), 'attendance': attendance.name});
    _changes.add(null);
  }
}

class FakeReportService implements ReportService {
  final items = <String, EventReport>{};
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<EventReport?> watch(String eventId) async* {
    yield items[eventId];
    yield* _changes.stream.map((_) => items[eventId]);
  }

  @override
  Future<void> save(EventReport report) async {
    items[report.eventId] = report;
    _changes.add(null);
  }
}

class FakeClubRequestService implements ClubRequestService {
  final items = <String, ClubRequest>{};
  bool isAdmin = false;
  final _changes = StreamController<void>.broadcast();

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  @override
  Stream<bool> watchIsAdmin(String uid) => _watch(() => isAdmin);

  @override
  Stream<ClubRequest?> watchMine(String uid) => _watch(() => items[uid]);

  @override
  Stream<List<ClubRequest>> watchAll() => _watch(() => items.values.toList());

  @override
  Future<void> submit(ClubRequest request) async {
    items[request.userId] = request;
    _changes.add(null);
  }

  void _decide(ClubRequest request, RequestStatus status, String reason) {
    items[request.userId] = ClubRequest.fromMap({
      ...request.toMap(),
      'status': status.name,
      'rejectReason': reason,
    });
    _changes.add(null);
  }

  @override
  Future<void> approve(ClubRequest request) async =>
      _decide(request, RequestStatus.approved, '');

  @override
  Future<void> reject(ClubRequest request, String reason) async =>
      _decide(request, RequestStatus.rejected, reason);

  @override
  Future<void> revoke(ClubRequest request, String reason) async =>
      _decide(request, RequestStatus.rejected, reason);
}

class FakeFollowService implements FollowService {
  final followed = <String>{};
  DateTime? seenAt;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<Set<String>> watch(String uid) async* {
    yield {...followed};
    yield* _changes.stream.map((_) => {...followed});
  }

  @override
  Future<void> follow(String uid, String clubId) async {
    followed.add(clubId);
    _changes.add(null);
  }

  @override
  Future<void> unfollow(String uid, String clubId) async {
    followed.remove(clubId);
    _changes.add(null);
  }

  @override
  Stream<DateTime?> watchSeenAt(String uid) async* {
    yield seenAt;
    yield* _changes.stream.map((_) => seenAt);
  }

  @override
  Future<void> markSeen(String uid) async {
    seenAt = DateTime.utc(2100);
    _changes.add(null);
  }
}

// Gerçek Firebase yerine geçen, testlerin yönettiği servisler.
class FakeAuthService implements AuthService {
  FakeAuthService([this._user]);

  final _changes = StreamController<AuthUser?>.broadcast();
  AuthUser? _user;

  // Bir sonraki işlemin fırlatacağı hata.
  Object? error;
  bool googleResult = true;
  bool verifiedOnServer = false;
  int verificationEmails = 0;
  int tokenRefreshes = 0;
  final calls = <String>[];

  @override
  bool sendVerificationOnNextScreen = false;

  void setUser(AuthUser? user) {
    _user = user;
    _changes.add(user);
  }

  void _call(String name) {
    calls.add(name);
    if (error != null) throw error!;
  }

  @override
  Stream<AuthUser?> get userChanges async* {
    yield _user;
    yield* _changes.stream;
  }

  @override
  AuthUser? get currentUser => _user;

  @override
  Future<void> signIn(String email, String password) async {
    _call('signIn');
    setUser(verifiedUser);
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _call('register');
    sendVerificationOnNextScreen = true;
    setUser(unverifiedUser);
  }

  @override
  Future<void> sendEmailVerification(String uid) async {
    _call('sendEmailVerification');
    verificationEmails++;
  }

  @override
  Future<bool> checkEmailVerified(String uid) async {
    _call('checkEmailVerified');
    if (verifiedOnServer) {
      // Gerçek SDK gibi: kullanıcı akışı token yenilenmeden haber verebilir.
      setUser(verifiedUser);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await refreshToken();
    }
    return verifiedOnServer;
  }

  @override
  Future<void> refreshToken() async {
    tokenRefreshes++;
  }

  @override
  Future<void> sendPasswordReset(String email) async => _call('reset');

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async => _call('changePassword');

  @override
  Future<bool> signInWithGoogle() async {
    _call('google');
    if (googleResult) setUser(verifiedUser);
    return googleResult;
  }

  @override
  Future<void> signOut() async {
    _call('signOut');
    setUser(null);
  }
}

const verifiedUser = AuthUser(
  uid: 'u1',
  email: 'ayse@example.org',
  emailVerified: true,
  displayName: 'Ayşe Yılmaz',
);

const unverifiedUser = AuthUser(
  uid: 'u1',
  email: 'ayse@example.org',
  emailVerified: false,
);

UserProfile completeProfile() => UserProfile(
  uid: 'u1',
  email: 'ayse@example.org',
  displayName: 'Ayşe Yılmaz',
  department: 'Bilgisayar Mühendisliği',
  year: 3,
  interests: const ['Müzik'],
);

class FakeProfileService implements ProfileService {
  FakeProfileService([this.saved]);

  UserProfile? saved;
  Object? watchError;
  Object? saveError;
  int watchCount = 0;
  // Verilirse, gerçek kurallar gibi token yenilenmeden okumayı reddeder.
  FakeAuthService? tokenSource;
  // true iken sunucudan hiç yanıt gelmez.
  bool silent = false;
  final _changes = StreamController<UserProfile?>.broadcast();

  @override
  Stream<UserProfile?> watch(String uid) async* {
    watchCount++;
    if (watchError != null) throw watchError!;
    if (tokenSource?.tokenRefreshes == 0) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
    }
    // Belge kimliği istenen UID'dir; gerçek servisteki gibi.
    final profile = saved;
    if (!silent) {
      yield profile == null ? null : UserProfile.fromMap(uid, profile.toMap());
    }
    yield* _changes.stream;
  }

  @override
  Future<void> save(UserProfile profile) async {
    if (saveError != null) throw saveError!;
    saved = profile;
    _changes.add(profile);
  }
}

FirebaseAuthException authError(String code) =>
    FirebaseAuthException(code: code);
