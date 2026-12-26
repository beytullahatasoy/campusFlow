import 'dart:async';

import 'package:campus_flow/models/user_profile.dart';
import 'package:campus_flow/services/auth_service.dart';
import 'package:campus_flow/services/profile_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Gerçek Firebase yerine geçen, testlerin yönettiği servisler.
class FakeAuthService implements AuthService {
  FakeAuthService([this._user]);

  final _changes = StreamController<AuthUser?>.broadcast();
  AuthUser? _user;

  // Bir sonraki işlemin fırlatacağı hata.
  Object? error;
  bool googleResult = true;
  bool verifiedOnServer = false;
  int verificationEmails = 0;
  int tokenRefreshes = 0;
  final calls = <String>[];

  @override
  bool sendVerificationOnNextScreen = false;

  void setUser(AuthUser? user) {
    _user = user;
    _changes.add(user);
  }

  void _call(String name) {
    calls.add(name);
    if (error != null) throw error!;
  }

  @override
  Stream<AuthUser?> get userChanges async* {
    yield _user;
    yield* _changes.stream;
  }

  @override
  AuthUser? get currentUser => _user;

  @override
  Future<void> signIn(String email, String password) async {
    _call('signIn');
    setUser(verifiedUser);
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _call('register');
    sendVerificationOnNextScreen = true;
    setUser(unverifiedUser);
  }

  @override
  Future<void> sendEmailVerification() async {
    _call('sendEmailVerification');
    verificationEmails++;
  }

  @override
  Future<bool> checkEmailVerified() async {
    _call('checkEmailVerified');
    if (verifiedOnServer) {
      // Gerçek SDK gibi: kullanıcı akışı token yenilenmeden haber verebilir.
      setUser(verifiedUser);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await refreshToken();
    }
    return verifiedOnServer;
  }

  @override
  Future<void> refreshToken() async {
    tokenRefreshes++;
  }

  @override
  Future<void> sendPasswordReset(String email) async => _call('reset');

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async => _call('changePassword');

  @override
  Future<bool> signInWithGoogle() async {
    _call('google');
    if (googleResult) setUser(verifiedUser);
    return googleResult;
  }

  @override
  Future<void> signOut() async {
    _call('signOut');
    setUser(null);
  }
}

const verifiedUser = AuthUser(
  uid: 'u1',
  email: 'ayse@example.org',
  emailVerified: true,
  displayName: 'Ayşe Yılmaz',
);

const unverifiedUser = AuthUser(
  uid: 'u1',
  email: 'ayse@example.org',
  emailVerified: false,
);

UserProfile completeProfile() => UserProfile(
  uid: 'u1',
  email: 'ayse@example.org',
  displayName: 'Ayşe Yılmaz',
  department: 'Bilgisayar Mühendisliği',
  year: 3,
  interests: const ['Müzik'],
);

class FakeProfileService implements ProfileService {
  FakeProfileService([this.saved]);

  UserProfile? saved;
  Object? watchError;
  Object? saveError;
  int watchCount = 0;
  // Verilirse, gerçek kurallar gibi token yenilenmeden okumayı reddeder.
  FakeAuthService? tokenSource;
  // true iken sunucudan hiç yanıt gelmez.
  bool silent = false;
  final _changes = StreamController<UserProfile?>.broadcast();

  @override
  Stream<UserProfile?> watch(String uid) async* {
    watchCount++;
    if (watchError != null) throw watchError!;
    if (tokenSource?.tokenRefreshes == 0) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
    }
    if (!silent) yield saved;
    yield* _changes.stream;
  }

  @override
  Future<void> save(UserProfile profile) async {
    if (saveError != null) throw saveError!;
    saved = profile;
    _changes.add(profile);
  }
}

FirebaseAuthException authError(String code) =>
    FirebaseAuthException(code: code);
