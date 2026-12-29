import 'package:campus_flow/main.dart';
import 'package:campus_flow/screens/auth/auth_gate.dart';
import 'package:campus_flow/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

const _googleUser = AuthUser(
  uid: 'u1',
  email: 'ayse@example.org',
  emailVerified: true,
  providers: ['google.com'],
);

Future<void> _pump(WidgetTester tester, FakeAuthService auth) async {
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
        registrationService: FakeRegistrationService(),
        reportService: FakeReportService(),
        requestService: FakeClubRequestService(),
        followService: FakeFollowService(),
        clock: () => DateTime.utc(2027, 3, 11, 12),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openProfileTab(WidgetTester tester) =>
    _tap(tester, find.byType(NavigationDestination).at(4));

Finder _field(String label) => find.widgetWithText(TextFormField, label);

void main() {
  testWidgets('sign out asks first; cancelling keeps the session', (
    tester,
  ) async {
    final auth = FakeAuthService(verifiedUser);
    await _pump(tester, auth);
    await _openProfileTab(tester);

    await _tap(tester, find.text('Çıkış yap'));
    expect(find.text('Çıkış yapılsın mı?'), findsOneWidget);
    await _tap(tester, find.text('Vazgeç'));
    expect(auth.calls, isNot(contains('signOut')));

    await _tap(tester, find.text('Çıkış yap'));
    await _tap(tester, find.text('Evet, çıkış yap'));
    expect(auth.calls, contains('signOut'));
    expect(find.widgetWithText(TextButton, 'Giriş yap'), findsOneWidget);
  });

  testWidgets('favorites of one account are not shown to the next one', (
    tester,
  ) async {
    final auth = FakeAuthService(verifiedUser);
    await _pump(tester, auth);
    await _tap(tester, find.byTooltip('Favorilere ekle').first);
    expect(find.byTooltip('Favorilerden çıkar'), findsWidgets);

    auth.setUser(null);
    await tester.pumpAndSettle();
    auth.setUser(
      const AuthUser(uid: 'u2', email: 'can@example.org', emailVerified: true),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Favorilerden çıkar'), findsNothing);
  });

  testWidgets('password account can change its password', (tester) async {
    final auth = FakeAuthService(verifiedUser);
    await _pump(tester, auth);
    await _openProfileTab(tester);
    await _tap(tester, find.text('Hesap ayarları'));
    await _tap(tester, find.text('Şifreyi değiştir'));

    await tester.enterText(_field('Mevcut şifre'), 'eski-sifre');
    await tester.enterText(_field('Yeni şifre'), 'yeni-sifre-1');
    await tester.enterText(_field('Yeni şifre tekrarı'), 'farkli-sifre');
    await _tap(tester, find.text('Şifreyi güncelle'));
    expect(find.text('Şifreler eşleşmiyor.'), findsOneWidget);
    expect(auth.calls, isNot(contains('changePassword')));

    await tester.enterText(_field('Yeni şifre tekrarı'), 'yeni-sifre-1');
    auth.error = authError('invalid-credential');
    await _tap(tester, find.text('Şifreyi güncelle'));
    expect(find.text('E-posta veya şifre hatalı.'), findsNothing);
    expect(find.text('Mevcut şifren hatalı.'), findsOneWidget);

    auth.error = null;
    await _tap(tester, find.text('Şifreyi güncelle'));
    expect(find.text('Şifren güncellendi.'), findsOneWidget);
    expect(find.text('Hesap ayarları'), findsOneWidget);
  });

  testWidgets('google account is not offered a password change', (
    tester,
  ) async {
    await _pump(tester, FakeAuthService(_googleUser));
    await _openProfileTab(tester);
    await _tap(tester, find.text('Hesap ayarları'));

    expect(find.text('Google'), findsOneWidget);
    expect(find.text('Şifreyi değiştir'), findsNothing);
    expect(find.textContaining('Google hesabından'), findsOneWidget);
  });

  testWidgets('back button returns to the home tab before leaving', (
    tester,
  ) async {
    await _pump(tester, FakeAuthService(verifiedUser));
    await _openProfileTab(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Merhaba, Ayşe'), findsOneWidget);
  });

  testWidgets('wide screens use a side menu', (tester) async {
    tester.view.physicalSize = const Size(1366, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pump(tester, FakeAuthService(verifiedUser));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  // Her genişlikte bütün sekmeler taşma olmadan çizilmeli.
  for (final width in [320.0, 360.0, 390.0, 430.0, 768.0, 1366.0, 1920.0]) {
    testWidgets('every tab lays out at ${width.toInt()} px', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = width < 400
          ? 1.6
          : 1;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await _pump(tester, FakeAuthService(verifiedUser));
      for (var tab = 0; tab < 5; tab++) {
        final menu = width >= 1000
            ? find.byType(NavigationRail)
            : find.byType(NavigationBar);
        final icons = [
          Icons.home_outlined,
          Icons.groups_outlined,
          Icons.local_activity_outlined,
          Icons.calendar_month_outlined,
          Icons.person_outline,
        ];
        if (tab > 0) {
          await tester.tap(
            find.descendant(of: menu, matching: find.byIcon(icons[tab])),
          );
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull, reason: 'tab $tab');
      }
    });
  }
}
