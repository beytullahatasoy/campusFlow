import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

// Ekranların ihtiyaç duyduğu oturum bilgileri.
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.email,
    required this.emailVerified,
    this.displayName,
  });

  final String uid;
  final String email;
  final bool emailVerified;
  final String? displayName;
}

// Firebase Authentication ile konuşan tek sınıf. Ekranlar Firebase'i doğrudan
// çağırmaz. Hatalar (FirebaseAuthException) çağıran ekrana iletilir.
class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;
  bool _googleReady = false;

  // Yeni kayıt olan kullanıcı için doğrulama ekranı bağlantıyı kendisi
  // gönderir; böylece gönderim hatası ekranda gösterilebilir.
  bool sendVerificationOnNextScreen = false;

  // Giriş, çıkış ve kullanıcı bilgisi değiştiğinde yeni değer yayınlar.
  Stream<AuthUser?> get userChanges => _auth.userChanges().map(_toAuthUser);

  AuthUser? get currentUser => _toAuthUser(_auth.currentUser);

  AuthUser? _toAuthUser(User? user) {
    if (user == null) return null;
    return AuthUser(
      uid: user.uid,
      email: user.email ?? '',
      emailVerified: user.emailVerified,
      displayName: user.displayName,
    );
  }

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    // Hesap oluşur oluşmaz AuthGate ekran değiştirdiği için bayrak önceden
    // ayarlanır.
    sendVerificationOnNextScreen = true;
    final UserCredential credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } catch (_) {
      sendVerificationOnNextScreen = false;
      rethrow;
    }
    try {
      await credential.user?.updateDisplayName(name.trim());
    } on FirebaseAuthException catch (error) {
      // Hesap açıldı; ad, profil ekranında yeniden sorulacak.
      debugPrint('Ad kaydedilemedi: ${error.code}');
    }
  }

  Future<void> sendEmailVerification() async {
    await _auth.setLanguageCode('tr');
    await _auth.currentUser?.sendEmailVerification();
  }

  // Kullanıcı bağlantıya tıkladıktan sonra telefondaki bilgi eskidir.
  // reload() hesabı yeniler. Güvenlik kuralları kimlik token'ına baktığı için
  // token da yenilenmelidir.
  Future<bool> checkEmailVerified() async {
    await _auth.currentUser?.reload();
    final verified = _auth.currentUser?.emailVerified ?? false;
    if (verified) await refreshToken();
    return verified;
  }

  Future<void> refreshToken() async {
    await _auth.currentUser?.getIdToken(true);
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.setLanguageCode('tr');
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      // Hesabın olup olmadığı dışarıya belli edilmez.
      if (error.code != 'user-not-found') rethrow;
    }
  }

  // Kullanıcı Google penceresini kapatırsa false döner.
  Future<bool> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        // Web'de Firebase'in açılır penceresi kullanılır.
        await _auth.signInWithPopup(GoogleAuthProvider());
        return true;
      }
      // Android'de google_sign_in paketiyle hesap seçilir, alınan kimlik
      // token'ı ile Firebase'e giriş yapılır.
      await _prepareGoogle();
      final account = await GoogleSignIn.instance.authenticate();
      final credential = GoogleAuthProvider.credential(
        idToken: account.authentication.idToken,
      );
      await _auth.signInWithCredential(credential);
      return true;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return false;
      rethrow;
    } on FirebaseAuthException catch (error) {
      if (error.code == 'popup-closed-by-user' ||
          error.code == 'cancelled-popup-request') {
        return false;
      }
      rethrow;
    }
  }

  Future<void> _prepareGoogle() async {
    if (_googleReady) return;
    // Sunucu istemci kimliği google-services.json dosyasından okunur.
    await GoogleSignIn.instance.initialize();
    _googleReady = true;
  }

  Future<void> signOut() async {
    sendVerificationOnNextScreen = false;
    if (!kIsWeb && _googleReady) {
      // Sonraki girişte hesap yeniden seçilebilsin.
      try {
        await GoogleSignIn.instance.signOut();
      } on GoogleSignInException catch (error) {
        debugPrint('Google çıkışı yapılamadı: ${error.code}');
      }
    }
    await _auth.signOut();
  }
}
