import 'package:campus_flow/main.dart';
import 'package:campus_flow/models/app_notification.dart';
import 'package:campus_flow/models/campus_event.dart';
import 'package:campus_flow/models/club_request.dart';
import 'package:campus_flow/models/event_task.dart';
import 'package:campus_flow/screens/admin/admin_panel_screen.dart';
import 'package:campus_flow/screens/auth/auth_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

const _request = ClubRequest(
  userId: 'u1',
  displayName: 'Ayşe Yılmaz',
  email: 'ayse@example.org',
  clubName: 'Robotik Topluluğu',
  category: 'technology',
  description: 'Robot atölyeleri',
  contact: 'robot@example.org',
  advisorName: 'Dr. Danışman',
  advisorEmail: 'danisman@example.org',
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  final now = DateTime.utc(2027, 3, 11, 12);

  CampusEvent event(
    String id, {
    EventStatus status = EventStatus.published,
    DateTime? publishedAt,
    DateTime? updatedAt,
  }) => CampusEvent(
    id: id,
    clubId: 'yazilim',
    title: id,
    description: '',
    category: 'technology',
    startsAt: now.add(const Duration(hours: 10)),
    endsAt: now.add(const Duration(hours: 12)),
    type: EventType.physical,
    venue: 'Lab',
    status: status,
    createdAt: now,
    publishedAt: publishedAt,
    updatedAt: updatedAt,
  );

  test('only registered or followed events create notifications', () {
    final published = now.subtract(const Duration(days: 2));
    final events = [event('yeni', publishedAt: published)];
    expect(buildNotifications(now: now, events: events), isEmpty);

    final followed = buildNotifications(
      now: now,
      events: events,
      followedClubIds: {'yazilim'},
    );
    expect(followed.single.title, startsWith('Yeni etkinlik'));

    // Üye olmayan katılımcı: güncelleme ve yaklaşma bildirimi alır.
    final registered = buildNotifications(
      now: now,
      events: [event('kayitli', publishedAt: published, updatedAt: now)],
      registeredEventIds: {'kayitli'},
    );
    expect(registered.map((item) => item.title), [
      'Etkinlik bilgileri güncellendi',
      'Etkinliğin yaklaşıyor',
    ]);

    final cancelled = buildNotifications(
      now: now,
      events: [event('iptal', status: EventStatus.cancelled, updatedAt: now)],
      registeredEventIds: {'iptal'},
    );
    expect(cancelled.single.title, 'Etkinlik iptal edildi');
  });

  test('tasks of closed events do not create notifications', () {
    EventTask task(String eventId) => EventTask(
      id: eventId,
      eventId: eventId,
      clubId: 'yazilim',
      title: eventId,
      description: '',
      dueAt: now,
      assignedTo: 'u1',
      assignedAt: now,
    );
    final items = buildNotifications(
      now: now,
      events: [
        event('acik'),
        event('tamam', status: EventStatus.completed),
        event('iptal', status: EventStatus.cancelled),
      ],
      // Taslak, öğrencinin etkinlik listesinde bulunmaz; bildirimi kalır.
      tasks: [task('acik'), task('tamam'), task('iptal'), task('taslak')],
    );
    expect(items.map((item) => item.message), ['acik', 'taslak']);
  });

  testWidgets('admin rejects with a reason and approves a new request', (
    tester,
  ) async {
    final service = FakeClubRequestService()..isAdmin = true;
    await service.submit(_request);
    await tester.pumpWidget(
      CampusFlowApp(home: AdminPanelScreen(service: service)),
    );
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Reddet'));
    await _tap(tester, find.text('Gönder'));
    expect(find.text('Gerekçe alanını doldur.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Doğrulanamadı');
    await _tap(tester, find.text('Gönder'));
    expect(service.items['u1']!.status, RequestStatus.rejected);
    expect(find.text('Bu bölümde başvuru yok.'), findsOneWidget);

    await service.submit(_request);
    await tester.pumpAndSettle();
    await _tap(tester, find.widgetWithText(FilledButton, 'Onayla'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Onayla').last);
    expect(service.items['u1']!.status, RequestStatus.approved);
  });

  testWidgets('signup choices apply for membership and open the request form', (
    tester,
  ) async {
    final memberships = FakeMembershipService();
    final follows = FakeFollowService();
    await tester.pumpWidget(
      CampusFlowApp(
        home: AuthGate(
          authService: FakeAuthService(verifiedUser),
          profileService: FakeProfileService(),
          clubService: FakeClubService(),
          membershipService: memberships,
          eventService: FakeEventService(),
          favoriteService: FakeFavoriteService(),
          taskService: FakeTaskService(),
          registrationService: FakeRegistrationService(),
          reportService: FakeReportService(),
          requestService: FakeClubRequestService(),
          followService: follows,
          clock: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Bölüm'),
      'Bilgisayar Mühendisliği',
    );
    await _tap(tester, find.byType(DropdownButtonFormField<int>));
    await _tap(tester, find.text('3. sınıf').last);
    await _tap(tester, find.text('Topluluk üyesiyim'));
    await _tap(tester, find.byType(FilterChip).first);
    await _tap(tester, find.text('Topluluk başkanıyım'));
    await _tap(tester, find.text('Kaydet'));

    expect(await memberships.watchForUser('u1').first, hasLength(1));
    expect(find.text('Başvuruyu gönder'), findsOneWidget);

    await _tap(tester, find.byType(BackButton));
    expect(find.byTooltip('Bildirimler'), findsOneWidget);
    expect(find.text('Sistem yönetimi'), findsNothing);
  });
}
