import 'package:campus_flow/main.dart';
import 'package:campus_flow/models/campus_event.dart';
import 'package:campus_flow/models/club.dart';
import 'package:campus_flow/models/favorites.dart';
import 'package:campus_flow/screens/manager/club_events_screen.dart';
import 'package:campus_flow/services/campus_services.dart';
import 'package:campus_flow/utils/validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

final _club = Club(
  id: 'yazilim',
  name: 'Yazılım Topluluğu',
  description: 'Kod atölyeleri',
  category: 'technology',
  contact: 'iletisim@example.org',
  adminUids: ['u1'],
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  test('event validators reject bad ranges and links', () {
    final start = DateTime.utc(2027, 3, 1, 10);
    expect(validateEventRange(start, start), isNotNull);
    expect(validateEventRange(start, null), isNotNull);
    expect(
      validateEventRange(start, start.add(const Duration(hours: 1))),
      isNull,
    );
    expect(validateLink('http://example.org'), isNotNull);
    expect(validateLink('https://example.org/oda'), isNull);
    expect(validateLink('', required: false), isNull);
    expect(validateText('  ab ', 'Ad', min: 3), isNotNull);
  });

  test('persisted favorites follow the service stream', () async {
    final service = FakeFavoriteService();
    final favorites = Favorites(service: service, uid: 'u1');
    await favorites.toggle('e1');
    await Future<void>.delayed(Duration.zero);
    expect(favorites.value, {'e1'});

    final reopened = Favorites(service: service, uid: 'u1');
    await Future<void>.delayed(Duration.zero);
    expect(reopened.value, {'e1'});
    favorites.dispose();
    reopened.dispose();
  });

  testWidgets('manager publishes one draft and deletes another', (
    tester,
  ) async {
    final events = FakeEventService([]);
    CampusEvent draft(String id, String title) => CampusEvent(
      id: id,
      clubId: 'yazilim',
      title: title,
      description: 'Açıklama',
      category: 'technology',
      startsAt: DateTime.utc(2099, 1, 1, 10),
      endsAt: DateTime.utc(2099, 1, 1, 12),
      type: EventType.physical,
      venue: 'Lab',
      status: EventStatus.draft,
      createdAt: DateTime.utc(2027),
    );
    events.items.addAll([draft('a', 'Yayınlanacak'), draft('b', 'Silinecek')]);
    await tester.pumpWidget(
      CampusFlowApp(
        home: ClubEventsScreen(
          club: _club,
          services: CampusServices(
            clubs: FakeClubService([_club]),
            memberships: FakeMembershipService(),
            events: events,
            favorites: FakeFavoriteService(),
            tasks: FakeTaskService(),
            registrations: FakeRegistrationService(),
            reports: FakeReportService(),
            requests: FakeClubRequestService(),
            follows: FakeFollowService(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Yayınlanacak'));
    await _tap(tester, find.text('Yayımla'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Yayımla').last);
    await _tap(tester, find.byType(BackButton));
    await _tap(tester, find.text('Silinecek'));
    await _tap(tester, find.text('Taslağı sil'));
    await _tap(tester, find.text('Sil'));

    expect(find.text('Bu bölümde etkinlik yok.'), findsOneWidget);
    expect(events.items.single.status, EventStatus.published);
  });

  testWidgets('event form keeps blank input and saves a new draft', (
    tester,
  ) async {
    final events = FakeEventService([]);
    await tester.pumpWidget(
      CampusFlowApp(
        home: ClubEventsScreen(
          club: _club,
          services: CampusServices(
            clubs: FakeClubService([_club]),
            memberships: FakeMembershipService(),
            events: events,
            favorites: FakeFavoriteService(),
            tasks: FakeTaskService(),
            registrations: FakeRegistrationService(),
            reports: FakeReportService(),
            requests: FakeClubRequestService(),
            follows: FakeFollowService(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Yeni etkinlik'));
    await _tap(tester, find.text('Taslak olarak kaydet'));

    expect(find.text('Etkinlik adı alanını doldur.'), findsOneWidget);
    expect(find.text('Başlangıç ve bitiş zamanını seç.'), findsOneWidget);
    expect(events.items, isEmpty);
  });
}
