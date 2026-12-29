import 'package:campus_flow/main.dart';
import 'package:campus_flow/screens/auth/auth_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<FakeRegistrationService> _start(
  WidgetTester tester,
  FakeAuthService auth,
) async {
  final registrations = FakeRegistrationService();
  await tester.pumpWidget(
    CampusFlowApp(
      home: AuthGate(
        authService: auth,
        profileService: FakeProfileService(completeProfile()),
        clubService: FakeClubService(),
        membershipService: FakeMembershipService(),
        eventService: FakeEventService(),
        favoriteService: FakeFavoriteService(),
        taskService: FakeTaskService(),
        registrationService: registrations,
        reportService: FakeReportService(),
        requestService: FakeClubRequestService(),
        followService: FakeFollowService(),
        clock: () => DateTime.utc(2027, 3, 11, 12),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return registrations;
}

void main() {
  testWidgets('guest browses events and is asked to sign in to act', (
    tester,
  ) async {
    final registrations = await _start(tester, FakeAuthService());

    expect(find.text('Merhaba'), findsOneWidget);
    expect(find.text('Flutter ile İlk Uygulaman'), findsOneWidget);
    expect(find.byTooltip('Bildirimler'), findsNothing);

    await _tap(tester, find.byTooltip('Favorilere ekle').first);
    expect(find.text('Bunun için giriş yapmalısın'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Favorilerden çıkar'), findsNothing);

    await _tap(tester, find.byType(NavigationDestination).at(4));
    expect(find.text('Hesabın'), findsOneWidget);
    expect(registrations.items, isEmpty);
  });

  testWidgets('after signing in the guest returns to the same event', (
    tester,
  ) async {
    final auth = FakeAuthService();
    final registrations = await _start(tester, auth);

    await _tap(tester, find.text('Flutter ile İlk Uygulaman'));
    await _tap(tester, find.text('Kayıt ol'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Giriş yap').last);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'E-posta'),
      'ayse@example.org',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Şifre'),
      'gizli-sifre',
    );
    await _tap(tester, find.widgetWithText(FilledButton, 'Giriş yap'));

    expect(find.text('Etkinlik detayı'), findsOneWidget);
    await _tap(tester, find.text('Kayıt ol'));
    expect(registrations.items.single.userId, 'u1');

    // Çıkış yapınca yine misafir ana sayfası açılır.
    auth.setUser(null);
    await tester.pumpAndSettle();
    expect(find.text('Merhaba'), findsOneWidget);
  });
}
