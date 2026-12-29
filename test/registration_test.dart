import 'package:campus_flow/main.dart';
import 'package:campus_flow/models/registration.dart';
import 'package:campus_flow/screens/manager/participants_screen.dart';
import 'package:campus_flow/screens/student/registration_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import 'sample_student_data.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  final start = DateTime.utc(2027, 3, 11, 12);
  final data = sampleStudentData(start);
  final event = data.events.firstWhere((e) => e.id == 'flutter-atolyesi');

  testWidgets('student registers, cancels, and cannot after start', (
    tester,
  ) async {
    final service = FakeRegistrationService();
    final now = ValueNotifier(start);
    await tester.pumpWidget(
      CampusFlowApp(
        home: Scaffold(
          body: RegistrationCard(
            event: event,
            now: now,
            profile: data.profile,
            service: service,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Kayıt ol'));
    expect(service.items.single.attendance, Attendance.unmarked);
    await _tap(tester, find.text('Kaydımı iptal et'));
    await _tap(tester, find.text('Kaydı iptal et'));
    expect(service.items, isEmpty);

    await _tap(tester, find.text('Kayıt ol'));
    now.value = event.startsAt;
    await tester.pumpAndSettle();
    expect(find.text('Kaydımı iptal et'), findsNothing);
    expect(find.text('Yoklama: Yoklama alınmadı'), findsOneWidget);
  });

  testWidgets('manager marks attendance only after the start', (tester) async {
    final service = FakeRegistrationService();
    await service.register(
      eventId: event.id,
      clubId: event.clubId,
      userId: 'u1',
      displayName: 'Ayşe Yılmaz',
    );
    Future<void> open(DateTime now) async {
      await tester.pumpWidget(
        CampusFlowApp(
          key: ValueKey(now),
          home: ParticipantsScreen(
            event: event,
            service: service,
            clock: () => now,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await open(start);
    expect(find.byType(ChoiceChip), findsNothing);
    await open(event.startsAt);
    await _tap(tester, find.widgetWithText(ChoiceChip, 'Katıldı'));
    expect(service.items.single.attendance, Attendance.present);
    expect(find.text('1 kayıt · 1 katıldı'), findsOneWidget);
  });
}
