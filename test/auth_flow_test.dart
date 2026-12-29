import 'package:campus_flow/main.dart';
import 'package:campus_flow/screens/auth/auth_gate.dart';
import 'package:campus_flow/screens/auth/startup_screen.dart';
import 'package:campus_flow/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

Future<void> _pump(
  WidgetTester tester,
  FakeAuthService auth, [
  FakeProfileService? profiles,
  bool useAuthEmulator = false,
]) async {
  await tester.pumpWidget(
    CampusFlowApp(
      home: AuthGate(
        authService: auth,
        profileService: profiles ?? FakeProfileService(),
        clubService: FakeClubService(),
        membershipService: FakeMembershipService(),
        eventService: FakeEventService(),
        favoriteService: FakeFavoriteService(),
        taskService: FakeTaskService(),
        registrationService: FakeRegistrationService(),
        reportService: FakeReportService(),
        requestService: FakeClubRequestService(),
        followService: FakeFollowService(),
        useAuthEmulator: useAuthEmulator,
        clock: () => DateTime.utc(2027, 3, 11, 12),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _field(String label) => find.widgetWithText(TextFormField, label);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _button(String label) => find.widgetWithText(FilledButton, label);

// Çıkış yapmış kullanıcı ana sayfayı görür; giriş ekranı üstteki düğmeyle açılır.
final _guestSignIn = find.widgetWithText(TextButton, 'Giriş yap');

Future<void> _openLogin(WidgetTester tester) => _tap(tester, _guestSignIn);

class _SignedOutFirebaseAuth implements FirebaseAuth {
  @override
  User? get currentUser => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'verification operations fail explicitly without an active session',
    () async {
      final auth = AuthService(auth: _SignedOutFirebaseAuth());
      final missingSession = throwsA(
        isA<FirebaseAuthException>().having(
          (error) => error.code,
          'code',
          'verification-session-ended',
        ),
      );
      await expectLater(auth.sendEmailVerification('student'), missingSession);
      await expectLater(auth.checkEmailVerified('student'), missingSession);
    },
  );

  testWidgets('signed out user opens login and invalid input is rejected', (
    tester,
  ) async {
    final auth = FakeAuthService();
    await _pump(tester, auth);
    expect(find.byType(NavigationBar), findsOneWidget);
    await _openLogin(tester);

    expect(find.text('Hesabın yok mu? Kayıt ol'), findsOneWidget);
    await tester.enterText(_field('E-posta'), 'yanlis-adres');
    await _tap(tester, _button('Giriş yap'));

    expect(find.text('Geçerli bir e-posta adresi yaz.'), findsOneWidget);
    expect(find.text('Şifre alanını doldur.'), findsOneWidget);
    expect(auth.calls, isEmpty);
  });

  testWidgets('wrong password shows one generic message', (tester) async {
    for (final code in ['wrong-password', 'user-not-found']) {
      final auth = FakeAuthService()..error = authError(code);
      await _pump(tester, auth);
      await _openLogin(tester);
      await tester.enterText(_field('E-posta'), 'ayse@example.org');
      await tester.enterText(_field('Şifre'), 'yanlis-sifre');
      await _tap(tester, _button('Giriş yap'));
      expect(find.text('E-posta veya şifre hatalı.'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('password can be shown and hidden', (tester) async {
    await _pump(tester, FakeAuthService());
    await _openLogin(tester);
    bool hidden() => tester
        .widget<EditableText>(
          find.descendant(
            of: _field('Şifre'),
            matching: find.byType(EditableText),
          ),
        )
        .obscureText;

    expect(hidden(), isTrue);
    await _tap(tester, find.byTooltip('Şifreyi göster'));
    expect(hidden(), isFalse);
  });

  testWidgets('register rejects different passwords, then asks to verify', (
    tester,
  ) async {
    final auth = FakeAuthService();
    await _pump(tester, auth);
    await _openLogin(tester);
    await _tap(tester, find.text('Hesabın yok mu? Kayıt ol'));

    await tester.enterText(_field('Ad soyad'), 'Ayşe Yılmaz');
    await tester.enterText(_field('E-posta'), 'ayse@example.org');
    await tester.enterText(_field('Şifre'), 'uzun-sifre-1');
    await tester.enterText(_field('Şifre tekrarı'), 'uzun-sifre-2');
    await _tap(tester, _button('Hesap oluştur'));
    expect(find.text('Şifreler eşleşmiyor.'), findsOneWidget);
    expect(auth.calls, isEmpty);

    await tester.enterText(_field('Şifre tekrarı'), 'uzun-sifre-1');
    await _tap(tester, _button('Hesap oluştur'));

    // Kayıt ekranı kapanır, doğrulama ekranı bağlantıyı gönderir.
    expect(find.text('E-postanı doğrula'), findsOneWidget);
    expect(
      find.text('Doğrulama e-postası istendi. Gelen kutunu kontrol et.'),
      findsOneWidget,
    );
    expect(auth.verificationEmails, 1);
  });

  testWidgets('failed first send can be retried in Auth emulator mode', (
    tester,
  ) async {
    final auth = FakeAuthService(unverifiedUser)
      ..sendVerificationOnNextScreen = true
      ..error = authError('network-request-failed');
    await _pump(tester, auth, null, true);

    expect(find.textContaining('Yerel Firebase emülatörü'), findsOneWidget);
    expect(find.textContaining('Bağlantı kurulamadı'), findsOneWidget);
    expect(auth.calls, ['sendEmailVerification']);
    expect(auth.verificationEmails, 0);

    auth.error = null;
    await _tap(tester, find.text('Bağlantıyı tekrar gönder'));
    expect(
      find.textContaining('Firebase emülatörü terminalini kontrol et'),
      findsOneWidget,
    );
    expect(find.textContaining('Doğrulama e-postası istendi'), findsNothing);
    expect(find.text('Tekrar gönder (60 sn)'), findsOneWidget);
    expect(auth.verificationEmails, 1);
  });

  testWidgets('session and rate-limit errors never show a send confirmation', (
    tester,
  ) async {
    final auth = FakeAuthService(unverifiedUser)
      ..error = authError('verification-session-ended');
    await _pump(tester, auth);

    await _tap(tester, find.text('Bağlantıyı tekrar gönder'));
    expect(find.text('Oturumun sona erdi. Tekrar giriş yap.'), findsOneWidget);
    expect(find.textContaining('Doğrulama e-postası istendi'), findsNothing);

    auth.error = authError('too-many-requests');
    await _tap(tester, find.text('Bağlantıyı tekrar gönder'));
    expect(find.textContaining('Çok fazla deneme yapıldı'), findsOneWidget);
    expect(find.text('Tekrar gönder (60 sn)'), findsOneWidget);
    expect(auth.verificationEmails, 0);
  });

  testWidgets('unverified user stays out and resend has a waiting time', (
    tester,
  ) async {
    final auth = FakeAuthService(unverifiedUser);
    final profiles = FakeProfileService(completeProfile())..tokenSource = auth;
    await _pump(tester, auth, profiles);

    expect(find.text('E-postanı doğrula'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(profiles.watchCount, 0);
    expect(auth.verificationEmails, 0);

    await _tap(tester, find.text('E-postamı doğruladım'));
    expect(find.text('E-posta adresin henüz doğrulanmamış.'), findsOneWidget);

    await _tap(tester, find.text('Bağlantıyı tekrar gönder'));
    expect(find.text('Tekrar gönder (60 sn)'), findsOneWidget);
    await _tap(tester, find.text('Tekrar gönder (60 sn)'));
    expect(auth.verificationEmails, 1);

    await tester.pump(const Duration(seconds: 60));
    await tester.pumpAndSettle();
    expect(find.text('Bağlantıyı tekrar gönder'), findsOneWidget);

    auth.verifiedOnServer = true;
    await _tap(tester, find.text('E-postamı doğruladım'));
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('missing profile is completed and saving can be retried', (
    tester,
  ) async {
    final profiles = FakeProfileService()
      ..saveError = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unavailable',
      );
    await _pump(tester, FakeAuthService(verifiedUser), profiles);

    expect(find.text('Profilini tamamla'), findsOneWidget);
    expect(find.text('Ayşe Yılmaz'), findsOneWidget);
    await _tap(tester, _button('Kaydet'));
    expect(find.text('Bölüm alanını doldur.'), findsOneWidget);
    expect(find.text('Sınıfını seç.'), findsOneWidget);

    await tester.enterText(_field('Bölüm'), 'Bilgisayar Mühendisliği');
    await _tap(tester, find.byType(DropdownButtonFormField<int>));
    await _tap(tester, find.text('Hazırlık').last);
    await tester.enterText(
      _field('İlgi alanları (isteğe bağlı)'),
      'Müzik, , Spor, Müzik',
    );
    await _tap(tester, _button('Kaydet'));
    expect(find.textContaining('Bağlantı kurulamadı'), findsOneWidget);

    profiles.saveError = null;
    await _tap(tester, _button('Kaydet'));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(profiles.saved!.email, 'ayse@example.org');
    expect(profiles.saved!.year, 0);
    expect(profiles.saved!.interests, ['Müzik', 'Spor']);
  });

  testWidgets('profile errors offer retry with a fresh token', (tester) async {
    final auth = FakeAuthService(verifiedUser);
    final profiles = FakeProfileService(completeProfile())
      ..watchError = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
    await _pump(tester, auth, profiles);
    expect(find.textContaining('erişim izni yok'), findsOneWidget);

    profiles.watchError = null;
    await _tap(tester, _button('Tekrar dene'));
    expect(auth.tokenRefreshes, 2);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('no server answer never opens the completion form', (
    tester,
  ) async {
    final auth = FakeAuthService(verifiedUser);
    final profiles = FakeProfileService(completeProfile())..silent = true;
    await tester.pumpWidget(
      CampusFlowApp(
        home: AuthGate(
          authService: auth,
          profileService: profiles,
          clubService: FakeClubService(),
          membershipService: FakeMembershipService(),
          eventService: FakeEventService(),
          favoriteService: FakeFavoriteService(),
          taskService: FakeTaskService(),
          registrationService: FakeRegistrationService(),
          reportService: FakeReportService(),
          requestService: FakeClubRequestService(),
          followService: FakeFollowService(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 10));

    expect(find.textContaining('Profil bekleniyor'), findsOneWidget);
    expect(find.text('Profilini tamamla'), findsNothing);

    profiles.silent = false;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('shows the real profile and updates it after editing', (
    tester,
  ) async {
    final profiles = FakeProfileService(completeProfile());
    await _pump(tester, FakeAuthService(verifiedUser), profiles);
    await _tap(tester, find.byType(NavigationDestination).at(4));

    expect(find.text('Ayşe Yılmaz'), findsOneWidget);
    expect(find.text('ayse@example.org'), findsOneWidget);
    expect(find.text('Deniz Kaya'), findsNothing);

    // Gerçek kullanıcıya örnek katılım veya üyelik gösterilmez.
    await _tap(tester, find.text('Katılımlarım'));
    expect(find.text('Henüz bir etkinliğe kayıt olmadın.'), findsOneWidget);
    await _tap(tester, find.byType(BackButton));

    await _tap(tester, find.text('Profili düzenle'));
    await tester.enterText(_field('Bölüm'), 'Elektrik Mühendisliği');
    await _tap(tester, _button('Kaydet'));
    expect(find.text('Elektrik Mühendisliği · 3. sınıf'), findsOneWidget);
  });

  testWidgets('sign out closes open pages and clears the session', (
    tester,
  ) async {
    final auth = FakeAuthService(verifiedUser);
    await _pump(tester, auth, FakeProfileService(completeProfile()));
    await _tap(tester, find.byType(NavigationDestination).at(4));
    await _tap(tester, find.text('Favorilerim'));
    expect(find.byType(BackButton), findsOneWidget);

    auth.setUser(null);
    await tester.pumpAndSettle();

    expect(_guestSignIn, findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    expect(navigator.canPop(), isFalse);
  });

  testWidgets('google sign in opens profile completion, cancel is reported', (
    tester,
  ) async {
    final auth = FakeAuthService()..googleResult = false;
    await _pump(tester, auth);
    await _openLogin(tester);
    await _tap(tester, find.text('Google ile giriş yap'));
    expect(find.text('Google ile giriş iptal edildi.'), findsOneWidget);

    auth.googleResult = true;
    await _tap(tester, find.text('Google ile giriş yap'));
    expect(find.text('Profilini tamamla'), findsOneWidget);
  });

  testWidgets('password reset never says whether the account exists', (
    tester,
  ) async {
    final auth = FakeAuthService();
    await _pump(tester, auth);
    await _openLogin(tester);
    await _tap(tester, find.text('Şifremi unuttum'));
    await tester.enterText(_field('E-posta'), 'ayse@example.org');
    await _tap(tester, _button('Bağlantı gönder'));

    expect(find.textContaining('kayıtlı bir hesap varsa'), findsOneWidget);
  });

  testWidgets('start failure shows retry and does not open the app', (
    tester,
  ) async {
    var attempts = 0;
    await tester.pumpWidget(
      CampusFlowApp(
        home: StartupScreen(
          initialize: () async {
            attempts++;
            if (attempts == 1) throw StateError('no network');
          },
          child: const Text('uygulama'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Uygulama başlatılamadı'), findsOneWidget);
    expect(find.text('uygulama'), findsNothing);

    await _tap(tester, find.text('Tekrar dene'));
    expect(find.text('uygulama'), findsOneWidget);
  });

  testWidgets('auth forms fit a small screen with large text and keyboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await _pump(tester, FakeAuthService());
    // Bu boyutta üst çubukta metin yerine simge vardır.
    await _tap(tester, find.byTooltip('Giriş yap'));
    await _tap(tester, find.text('Hesabın yok mu? Kayıt ol'));
    await tester.ensureVisible(_button('Hesap oluştur'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    for (final auth in [
      FakeAuthService(unverifiedUser),
      FakeAuthService(verifiedUser),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, auth);
      expect(tester.takeException(), isNull);
    }
  });
}
