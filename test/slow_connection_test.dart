import 'dart:async';

import 'package:campus_flow/main.dart';
import 'package:campus_flow/models/event_task.dart';
import 'package:campus_flow/screens/manager/task_form_screen.dart';
import 'package:campus_flow/screens/student/registration_card.dart';
import 'package:campus_flow/utils/slow_write.dart';
import 'package:campus_flow/widgets/club_load_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import 'sample_student_data.dart';

// Bağlantı gelene kadar yanıt vermeyen kayıt servisi.
class _SlowRegistrationService extends FakeRegistrationService {
  final connection = Completer<void>();
  int calls = 0;

  @override
  Future<void> register({
    required String eventId,
    required String clubId,
    required String userId,
    required String displayName,
  }) async {
    calls++;
    await connection.future;
    await super.register(
      eventId: eventId,
      clubId: clubId,
      userId: userId,
      displayName: displayName,
    );
  }
}

void main() {
  final start = DateTime.utc(2027, 3, 11, 12);
  final data = sampleStudentData(start);

  testWidgets('a slow write stays locked and finishes once', (tester) async {
    final service = _SlowRegistrationService();
    await tester.pumpWidget(
      CampusFlowApp(
        home: Scaffold(
          body: RegistrationCard(
            event: data.events.firstWhere((e) => e.id == 'flutter-atolyesi'),
            now: ValueNotifier(start),
            profile: data.profile,
            service: service,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final button = find.byType(FilledButton);
    await tester.tap(button);
    await tester.pump();
    expect(find.text(slowWriteMessage), findsNothing);

    await tester.pump(slowWriteNotice);
    await tester.pump();
    expect(find.text(slowWriteMessage), findsOneWidget);
    // Bekleyen işlem varken ikinci dokunuş yeni yazma başlatmaz.
    await tester.tap(button, warnIfMissed: false);
    await tester.pump();
    expect(service.calls, 1);

    service.connection.complete();
    await tester.pumpAndSettle();
    expect(service.items, hasLength(1));
    expect(find.text('Kaydımı iptal et'), findsOneWidget);
  });

  testWidgets('retrying a failed task form reuses the same id', (tester) async {
    final sent = <EventTask>[];
    await tester.pumpWidget(
      CampusFlowApp(
        home: TaskFormScreen(
          taskId: 'gorev-1',
          eventId: 'e1',
          clubId: 'yazilim',
          members: const [],
          onSave: (task) async {
            sent.add(task);
            throw TimeoutException('yanıt yok');
          },
        ),
      ),
    );
    await tester.enterText(find.byType(TextFormField).first, 'Afiş hazırla');
    await tester.tap(find.text('Son tarih seç'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await tester.ensureVisible(find.text('Kaydet'));
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
    }
    expect(sent.map((task) => task.id), ['gorev-1', 'gorev-1']);
  });

  testWidgets('long loading explains itself and offers a retry', (
    tester,
  ) async {
    var retries = 0;
    await tester.pumpWidget(
      CampusFlowApp(
        home: Scaffold(body: ClubLoadState(onRetry: () => retries++)),
      ),
    );
    expect(find.text('Tekrar dene'), findsNothing);
    await tester.pump(const Duration(seconds: 10));
    await tester.tap(find.text('Tekrar dene'));
    expect(retries, 1);
  });
}
