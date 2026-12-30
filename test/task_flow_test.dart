import 'package:campus_flow/main.dart';
import 'package:campus_flow/models/club.dart';
import 'package:campus_flow/models/event_task.dart';
import 'package:campus_flow/models/membership.dart';
import 'package:campus_flow/screens/manager/event_tasks_screen.dart';
import 'package:campus_flow/screens/student/my_tasks_screen.dart';
import 'package:campus_flow/services/campus_services.dart';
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
  final data = sampleStudentData(DateTime.utc(2027, 3, 11, 12));

  CampusServices services(
    FakeMembershipService memberships,
    FakeTaskService tasks,
  ) => CampusServices(
    clubs: FakeClubService([
      Club(
        id: 'yazilim',
        name: 'Yazılım Topluluğu',
        description: '',
        category: 'technology',
        contact: '',
      ),
    ]),
    memberships: memberships,
    events: FakeEventService(),
    favorites: FakeFavoriteService(),
    tasks: tasks,
    registrations: FakeRegistrationService(),
    reports: FakeReportService(),
    requests: FakeClubRequestService(),
    follows: FakeFollowService(),
  );

  EventTask task(String? assignee, [String eventId = 'flutter-atolyesi']) =>
      EventTask(
        id: '',
        eventId: eventId,
        clubId: 'yazilim',
        title: 'Afiş hazırla',
        description: '',
        dueAt: DateTime.utc(2027, 3, 12),
        assignedTo: assignee,
      );

  testWidgets('assignee completes own task and loses it with membership', (
    tester,
  ) async {
    final memberships = FakeMembershipService();
    final tasks = FakeTaskService();
    await memberships.apply(
      clubId: 'yazilim',
      userId: data.profile.uid,
      displayName: data.profile.displayName,
    );
    final record =
        (await memberships.watchForUser(data.profile.uid).first).single;
    await memberships.changeStatus(record, MembershipStatus.approved);
    await tasks.save(task(data.profile.uid));

    await tester.pumpWidget(
      CampusFlowApp(
        home: MyTasksScreen(data: data, services: services(memberships, tasks)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Afiş hazırla'), findsOneWidget);
    await _tap(tester, find.widgetWithText(ChoiceChip, 'Tamamlandı'));
    expect(tasks.items.single.status, TaskStatus.done);

    await memberships.changeStatus(record, MembershipStatus.removed);
    await tester.pumpAndSettle();
    expect(find.text('Afiş hazırla'), findsNothing);
  });

  testWidgets('manager adds a task and sees progress', (tester) async {
    final tasks = FakeTaskService();
    final event = data.events.firstWhere((e) => e.id == 'flutter-atolyesi');
    await tester.pumpWidget(
      CampusFlowApp(
        home: EventTasksScreen(
          event: event,
          services: services(FakeMembershipService(), tasks),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('0/0 görev tamamlandı (%0)'), findsOneWidget);
    await tasks.save(task(null));
    await tester.pumpAndSettle();
    await _tap(tester, find.widgetWithText(ChoiceChip, 'Tamamlandı'));
    expect(find.text('1/1 görev tamamlandı (%100)'), findsOneWidget);

    await _tap(tester, find.text('Görev ekle'));
    await _tap(tester, find.text('Kaydet'));
    expect(find.text('Başlık alanını doldur.'), findsOneWidget);
    expect(tasks.items, hasLength(1));
  });

  for (final eventId in ['fotograf-sergisi', 'acik-hava-antrenmani']) {
    testWidgets('tasks of closed event $eventId are read only', (tester) async {
      final memberships = FakeMembershipService();
      final tasks = FakeTaskService();
      await memberships.apply(
        clubId: 'yazilim',
        userId: data.profile.uid,
        displayName: data.profile.displayName,
      );
      final record =
          (await memberships.watchForUser(data.profile.uid).first).single;
      await memberships.changeStatus(record, MembershipStatus.approved);
      await tasks.save(task(data.profile.uid, eventId));
      final event = data.events.firstWhere((e) => e.id == eventId);

      void expectLocked() {
        expect(find.text('Afiş hazırla'), findsOneWidget);
        final chips = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip));
        expect(chips, hasLength(3));
        expect(chips.every((chip) => chip.onSelected == null), isTrue);
      }

      await tester.pumpWidget(
        CampusFlowApp(
          home: MyTasksScreen(
            data: data,
            services: services(memberships, tasks),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expectLocked();

      // Örnek etkinlik başka topluluğun; görev sorgusu onun kimliğini kullanır.
      await tasks.save(
        EventTask.fromMap(tasks.items.single.id, {
          ...tasks.items.single.toMap(),
          'clubId': event.clubId,
        }),
      );
      await tester.pumpWidget(
        CampusFlowApp(
          key: const ValueKey('manager'),
          home: EventTasksScreen(
            event: event,
            services: services(memberships, tasks),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expectLocked();
      expect(find.text('Görev ekle'), findsNothing);
      expect(find.byTooltip('Görevi düzenle'), findsNothing);
      expect(find.byTooltip('Görevi sil'), findsNothing);
    });
  }
}
