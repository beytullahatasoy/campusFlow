import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/student_data.dart';
import '../../models/campus_event.dart';
import '../../models/club.dart';
import '../../models/registration.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../services/club_request_service.dart';
import '../../services/campus_services.dart';
import '../../services/club_service.dart';
import '../../services/event_service.dart';
import '../../services/favorite_service.dart';
import '../../services/follow_service.dart';
import '../../services/membership_service.dart';
import '../../services/profile_service.dart';
import '../../services/registration_service.dart';
import '../../services/report_service.dart';
import '../../services/task_service.dart';
import '../../utils/error_messages.dart';
import '../../widgets/confirm_sign_out.dart';
import '../../widgets/status_screen.dart';
import '../student/account_settings_screen.dart';
import '../student/student_shell.dart';
import 'login_screen.dart';
import 'profile_form_screen.dart';
import 'register_screen.dart';
import 'verify_email_screen.dart';

// Uygulamanın kapısı. Kullanıcının durumuna göre hangi ekranın açılacağına
// yalnızca burada karar verilir.
class AuthGate extends StatefulWidget {
  const AuthGate({
    this.authService,
    this.profileService,
    this.clubService,
    this.membershipService,
    this.eventService,
    this.favoriteService,
    this.taskService,
    this.registrationService,
    this.reportService,
    this.requestService,
    this.followService,
    this.useAuthEmulator = false,
    this.clock = DateTime.now,
    super.key,
  });

  // Testlerde sahte servisler verilir; uygulamada boş bırakılır.
  final AuthService? authService;
  final ProfileService? profileService;
  final ClubService? clubService;
  final MembershipService? membershipService;
  final EventService? eventService;
  final FavoriteService? favoriteService;
  final TaskService? taskService;
  final RegistrationService? registrationService;
  final ReportService? reportService;
  final ClubRequestService? requestService;
  final FollowService? followService;
  final bool useAuthEmulator;
  final DateTime Function() clock;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthService _auth = widget.authService ?? AuthService();
  late final ProfileService _profiles =
      widget.profileService ?? ProfileService();

  late final _services = CampusServices(
    clubs: widget.clubService ?? ClubService(),
    memberships: widget.membershipService ?? MembershipService(),
    events: widget.eventService ?? EventService(),
    favorites: widget.favoriteService ?? FavoriteService(),
    tasks: widget.taskService ?? TaskService(),
    registrations: widget.registrationService ?? RegistrationService(),
    reports: widget.reportService ?? ReportService(),
    requests: widget.requestService ?? ClubRequestService(),
    follows: widget.followService ?? FollowService(),
  );

  StreamSubscription<AuthUser?>? _subscription;
  Stream<UserProfile?>? _profileStream;
  Stream<List<Club>>? _clubStream;
  Stream<List<CampusEvent>>? _eventStream;
  Stream<List<Registration>>? _registrationStream;
  String? _uid;
  SignupChoices? _choices;
  bool _openRequest = false;
  // Misafirin giriş öncesinde baktığı sayfa.
  CampusEvent? _returnEvent;
  Club? _returnClub;
  Stream<List<Club>>? _signupClubs;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _subscription = _auth.userChanges.listen(_onUserChanged);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _onUserChanged(AuthUser? user) {
    final changed = user?.uid != _uid;
    // Kullanıcı değiştiyse üstte açık kalan sayfalar kapatılır. Böylece çıkış
    // yapan biri geri tuşuyla korumalı ekranlara dönemez.
    if (_ready && changed) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
    // Çıkış yapınca (veya doğrulama yarıda kalınca) dönüş hedefi unutulur.
    if (user == null && changed) {
      _returnEvent = null;
      _returnClub = null;
    }
    setState(() {
      _ready = true;
      if (changed) {
        _uid = user?.uid;
        _profileStream = null;
        _clubStream = null;
        _eventStream = null;
        _registrationStream = null;
        _signupClubs = null;
        _choices = null;
        _openRequest = false;
      }
    });
  }

  Future<void> _signOut() async {
    if (!await confirmSignOut(context) || !mounted) return;
    try {
      await _auth.signOut();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage(error))));
    }
  }

  // Profil okunmadan önce token yenilenir: e-posta yeni doğrulandıysa eldeki
  // eski token "doğrulanmamış" der ve güvenlik kuralları isteği reddeder.
  Stream<UserProfile?> _openProfile(String uid) async* {
    try {
      await _auth.refreshToken().timeout(const Duration(seconds: 8));
    } catch (error) {
      // İnternet yoksa yine de profil akışı denenir.
      debugPrint('Token yenilenemedi: $error');
    }
    yield* _profiles.watch(uid);
  }

  void _retryProfile(String uid) {
    setState(() {
      _profileStream = _openProfile(uid);
    });
  }

  // Profil kaydedildikten sonra seçilen topluluklara üyelik başvurusu gider.
  // Kural, başvurudaki adı profilden doğruladığı için sıra önemlidir.
  Future<void> _completeProfile(UserProfile profile) async {
    final choices = _choices;
    final messenger = ScaffoldMessenger.of(context);
    _openRequest = choices?.president ?? false;
    await _profiles.save(profile);
    var failed = false;
    for (final clubId in choices?.clubIds ?? const <String>{}) {
      try {
        await _services.memberships.apply(
          clubId: clubId,
          userId: profile.uid,
          displayName: profile.displayName,
        );
      } catch (error) {
        debugPrint('Üyelik başvurusu gönderilemedi: $error');
        failed = true;
      }
    }
    if (failed) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Bazı üyelik başvuruları gönderilemedi. Topluluk sayfasından '
            'tekrar başvurabilirsin.',
          ),
        ),
      );
    }
  }

  // Giriş yapmadan gezinme: yalnız herkese açık etkinlik ve topluluklar.
  Widget _guestShell() {
    _clubStream ??= _services.clubs.watchAll();
    _eventStream ??= _services.events.watchPublic();
    return StreamBuilder<List<Club>>(
      key: const ValueKey('guest'),
      stream: _clubStream,
      builder: (context, clubs) => StreamBuilder<List<CampusEvent>>(
        stream: _eventStream,
        builder: (context, events) => StudentShell(
          key: const ValueKey('guest'),
          clock: widget.clock,
          data: StudentData(
            clubs: clubs.data ?? const [],
            events: events.data ?? const [],
            profile: UserProfile(
              uid: '',
              email: '',
              displayName: '',
              department: '',
              year: -1,
              interests: const [],
            ),
          ),
          services: _services,
          onSignIn: _openSignIn,
          clubsLoading: clubs.connectionState == ConnectionState.waiting,
          clubsError: clubs.error,
          onRetryClubs: () =>
              setState(() => _clubStream = _services.clubs.watchAll()),
          eventsLoading: events.connectionState == ConnectionState.waiting,
          eventsError: events.error,
          onRetryEvents: () =>
              setState(() => _eventStream = _services.events.watchPublic()),
        ),
      ),
    );
  }

  Future<void> _openSignIn({
    required bool register,
    CampusEvent? event,
    Club? club,
  }) async {
    _returnEvent = event;
    _returnClub = club;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => register
            ? RegisterScreen(authService: _auth)
            : LoginScreen(authService: _auth),
      ),
    );
    // Giriş yapmadan geri dönüldüyse hedef unutulur.
    if (mounted && _auth.currentUser == null) {
      _returnEvent = null;
      _returnClub = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const StatusScreen(loading: true);

    final user = _auth.currentUser;
    if (user == null) return _guestShell();

    if (!user.emailVerified) {
      return VerifyEmailScreen(
        key: ValueKey(user.uid),
        authService: _auth,
        uid: user.uid,
        email: user.email,
        useAuthEmulator: widget.useAuthEmulator,
        onVerified: () => setState(() {}),
        onSignOut: _signOut,
      );
    }

    // Profil akışı yalnızca doğrulanmış kullanıcı için açılır ve saklanır.
    _profileStream ??= _openProfile(user.uid);

    // StreamBuilder: profil belgesi değiştikçe ekran yeniden çizilir.
    return StreamBuilder<UserProfile?>(
      key: ValueKey(user.uid),
      stream: _profileStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SlowLoadingScreen(
            onRetry: () => _retryProfile(user.uid),
            onSignOut: _signOut,
          );
        }
        if (snapshot.hasError) {
          return StatusScreen(
            message: errorMessage(snapshot.error!),
            onRetry: () => _retryProfile(user.uid),
            onSignOut: _signOut,
          );
        }

        final saved = snapshot.data;
        if (saved == null || !saved.isComplete) {
          return ProfileFormScreen(
            key: ValueKey('complete-${user.uid}'),
            profile: _formProfile(user, saved),
            onSave: _completeProfile,
            clubs: _signupClubs ??= _services.clubs.watchAll(),
            onChoices: (choices) => _choices = choices,
            onSignOut: _signOut,
          );
        }

        _clubStream ??= _services.clubs.watchAll();
        _eventStream ??= _services.events.watchPublic();
        _registrationStream ??= _services.registrations.watchForUser(user.uid);
        // İç içe StreamBuilder: topluluk veya etkinlik değişince ekran güncellenir.
        return StreamBuilder<List<Club>>(
          key: ValueKey(user.uid),
          stream: _clubStream,
          builder: (context, clubs) => StreamBuilder<List<CampusEvent>>(
            stream: _eventStream,
            builder: (context, events) => StreamBuilder<List<Registration>>(
              stream: _registrationStream,
              builder: (context, registrations) => StudentShell(
                key: ValueKey(user.uid),
                clock: widget.clock,
                data: StudentData(
                  clubs: clubs.data ?? const [],
                  events: events.data ?? const [],
                  profile: saved,
                  registeredEventIds: (registrations.data ?? const []).map(
                    (item) => item.eventId,
                  ),
                ),
                services: _services,
                initialEvent: _returnEvent,
                initialClub: _returnClub,
                onInitialOpened: () {
                  _returnEvent = null;
                  _returnClub = null;
                },
                openClubRequest: _openRequest,
                onClubRequestOpened: () => _openRequest = false,
                clubsLoading: clubs.connectionState == ConnectionState.waiting,
                clubsError: clubs.error,
                onRetryClubs: () =>
                    setState(() => _clubStream = _services.clubs.watchAll()),
                eventsLoading:
                    events.connectionState == ConnectionState.waiting,
                eventsError: events.error,
                onRetryEvents: () => setState(
                  () => _eventStream = _services.events.watchPublic(),
                ),
                photoUrl: user.photoUrl,
                onEditProfile: () => _editProfile(user, saved),
                onOpenSettings: () => _openSettings(user),
                onSignOut: _signOut,
              ),
            ),
          ),
        );
      },
    );
  }

  void _openSettings(AuthUser user) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AccountSettingsScreen(
          authService: _auth,
          user: user,
          onSignOut: _signOut,
        ),
      ),
    );
  }

  // Forma, varsa kayıtlı bilgiler; yoksa hesaptaki ad yazılır. E-posta her
  // zaman oturumdaki adrestir.
  UserProfile _formProfile(AuthUser user, UserProfile? saved) {
    final savedName = saved?.displayName ?? '';
    return UserProfile(
      uid: user.uid,
      email: user.email,
      displayName: savedName.isNotEmpty ? savedName : user.displayName ?? '',
      department: saved?.department ?? '',
      year: saved?.year ?? -1,
      interests: saved?.interests ?? const [],
      createdAt: saved?.createdAt,
    );
  }

  void _editProfile(AuthUser user, UserProfile saved) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ProfileFormScreen(
          profile: _formProfile(user, saved),
          onSave: _profiles.save,
        ),
      ),
    );
  }
}
