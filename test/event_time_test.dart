import 'package:campus_flow/data/student_data.dart';
import 'package:campus_flow/main.dart';
import 'package:campus_flow/models/campus_event.dart';
import 'package:campus_flow/screens/student/student_shell.dart';
import 'package:campus_flow/services/campus_services.dart';
import 'package:campus_flow/utils/turkish_search.dart';
import 'package:campus_flow/utils/validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import 'sample_student_data.dart';

final _start = DateTime.utc(2027, 3, 11, 12);

CampusEvent _event() => CampusEvent(
  id: 'e',
  clubId: 'spor',
  title: 'Deneme Etkinliği',
  category: 'sports',
  startsAt: _start,
  endsAt: _start.add(const Duration(hours: 2)),
  type: EventType.physical,
  venue: 'Salon',
  description: 'Açıklama',
  status: EventStatus.published,
  createdAt: _start,
);

StudentData _dataWith(CampusEvent event) {
  final sample = sampleStudentData(_start);
  return StudentData(
    clubs: sample.clubs,
    events: [event],
    profile: sample.profile,
  );
}

void main() {
  test('status follows the clock', () {
    final event = _event();
    final before = _start.subtract(const Duration(minutes: 1));
    final during = _start.add(const Duration(hours: 1));
    final after = _start.add(const Duration(hours: 2));

    expect(event.statusLabel(before), 'Yaklaşan');
    expect(event.acceptsParticipation(before), isTrue);
    expect(event.statusLabel(during), 'Devam ediyor');
    expect(event.acceptsParticipation(during), isFalse);
    expect(event.isArchived(during), isFalse);
    expect(event.statusLabel(after), 'Sona erdi');
    expect(event.isArchived(after), isTrue);
  });

  test('search ignores Turkish letters and letter case', () {
    expect(matchesSearch('fotograf', ['Kampüs Fotoğraf Yürüyüşü']), isTrue);
    expect(matchesSearch('FOTOĞRAF', ['fotoğrafçılık']), isTrue);
    expect(matchesSearch('ışık', ['ISIK ve gölge']), isTrue);
    expect(matchesSearch('isik', ['Işık']), isTrue);
    expect(matchesSearch('İPTAL', ['iptal edildi']), isTrue);
    expect(matchesSearch('müzik', ['Spor']), isFalse);
  });

  test('full name needs two words made of letters', () {
    for (final wrong in ['', '   ', '1', 'Deniz', 'Deniz 123', '.. ..1']) {
      expect(validateFullName(wrong), isNotNull, reason: wrong);
    }
    expect(validateFullName('Deniz Kaya'), isNull);
    expect(validateFullName('  Ayşe Nur Öztürk '), isNull);
    expect(validateFullName('José García'), isNull);
  });

  testWidgets('clock updates while the app stays open', (tester) async {
    var now = _start.subtract(const Duration(minutes: 1));
    await tester.pumpWidget(
      CampusFlowApp(
        home: StudentShell(
          data: _dataWith(_event()),
          clock: () => now,
          services: CampusServices(
            clubs: FakeClubService(),
            memberships: FakeMembershipService(),
            events: FakeEventService([_event()]),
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
    await tester.ensureVisible(find.text('Deneme Etkinliği'));
    await tester.tap(find.text('Deneme Etkinliği'));
    await tester.pumpAndSettle();
    expect(find.text('Kayıt ol'), findsOneWidget);

    now = _start.add(const Duration(minutes: 1));
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Devam ediyor'), findsOneWidget);
    expect(find.text('Kayıt ol'), findsNothing);

    // Devam eden etkinlik ana sayfada görünmeye devam eder.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Deneme Etkinliği'), findsOneWidget);
    expect(find.text('Devam ediyor'), findsOneWidget);

    now = _start.add(const Duration(hours: 3));
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Deneme Etkinliği'), findsNothing);
    expect(find.text('Yaklaşan etkinlik bulunmuyor.'), findsOneWidget);
  });

  testWidgets('event search finds club names and descriptions', (tester) async {
    await tester.pumpWidget(
      CampusFlowApp(
        home: StudentShell(
          data: sampleStudentData(_start),
          clock: () => _start,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(NavigationDestination).at(2));
    await tester.pumpAndSettle();

    for (final query in ['fotograf', 'perspektif', 'Fotoğrafçılık Top']) {
      await tester.enterText(find.byType(TextField), query);
      await tester.pumpAndSettle();
      expect(
        find.text('Kampüs Fotoğraf Yürüyüşü'),
        findsOneWidget,
        reason: query,
      );
      expect(find.text('Flutter ile İlk Uygulaman'), findsNothing);
    }
  });
}
