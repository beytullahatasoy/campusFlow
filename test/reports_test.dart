import 'package:campus_flow/main.dart';
import 'package:campus_flow/models/club_stats.dart';
import 'package:campus_flow/models/membership.dart';
import 'package:campus_flow/models/registration.dart';
import 'package:campus_flow/screens/manager/report_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import 'sample_student_data.dart';

void main() {
  final data = sampleStudentData(DateTime.utc(2027, 3, 11, 12));

  test('statistics come from records and never divide by zero', () {
    final empty = ClubStats(
      memberships: const [],
      events: const [],
      registrations: const [],
      tasks: const [],
    );
    expect(empty.attendancePercent, 0);
    expect(empty.taskProgress.ratio, 0);

    Registration row(
      String uid,
      Attendance attendance, [
      String eventId = 'fotograf-sergisi',
    ]) => Registration(
      eventId: eventId,
      clubId: 'yazilim',
      userId: uid,
      displayName: uid,
      attendance: attendance,
    );
    final stats = ClubStats(
      memberships: const [
        Membership(
          clubId: 'yazilim',
          userId: 'a',
          displayName: 'A',
          status: MembershipStatus.approved,
          createdAt: null,
        ),
        Membership(
          clubId: 'yazilim',
          userId: 'b',
          displayName: 'B',
          status: MembershipStatus.pending,
          createdAt: null,
        ),
      ],
      events: data.events,
      registrations: [
        row('a', Attendance.present),
        row('b', Attendance.absent),
        row('c', Attendance.unmarked),
        // Gelecek ve iptal edilen etkinlikler yüzdeye girmez.
        row('a', Attendance.unmarked, 'flutter-atolyesi'),
        row('b', Attendance.present, 'flutter-atolyesi'),
        row('a', Attendance.unmarked, 'acik-hava-antrenmani'),
      ],
      tasks: const [],
    );
    expect(stats.members, 1);
    expect(stats.totalEvents, 6);
    expect(stats.completedEvents, 1);
    expect(stats.registrations, 6);
    expect(stats.completedRegistrations, 3);
    expect(stats.attended, 1);
    expect(stats.attendancePercent, 33);
  });

  testWidgets('report requires every field, then saves and can be edited', (
    tester,
  ) async {
    // Formun tamamı görünsün diye uzun bir test ekranı.
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final service = FakeReportService();
    final event = data.events.firstWhere((e) => e.id == 'fotograf-sergisi');
    await tester.pumpWidget(
      CampusFlowApp(
        home: ReportScreen(event: event, service: service),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> save() async {
      final button = find.text('Raporu kaydet');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    await save();
    expect(find.text('Amaç alanını doldur.'), findsOneWidget);
    expect(service.items, isEmpty);

    final fields = find.byType(TextFormField);
    for (var i = 0; i < 4; i++) {
      await tester.ensureVisible(fields.at(i));
      await tester.enterText(fields.at(i), 'Metin $i');
    }
    await save();
    expect(service.items[event.id]!.evaluation, 'Metin 3');

    await tester.ensureVisible(fields.at(0));
    await tester.enterText(fields.at(0), 'Güncel amaç');
    await save();
    expect(service.items, hasLength(1));
    expect(service.items[event.id]!.purpose, 'Güncel amaç');
  });
}
