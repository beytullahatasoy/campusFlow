import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

const _noConnection =
    'Bağlantı kurulamadı. İnternetini kontrol edip tekrar dene.';

// Teknik hata kodlarını kullanıcıya gösterilecek Türkçe mesaja çevirir.
String errorMessage(Object error) {
  if (error is TimeoutException) return _noConnection;
  if (error is GoogleSignInException) {
    if (error.code == GoogleSignInExceptionCode.clientConfigurationError ||
        error.code == GoogleSignInExceptionCode.providerConfigurationError) {
      return 'Google ile giriş bu cihaz için henüz ayarlanmamış. E-posta ile '
          'giriş yapabilirsin.';
    }
    return 'Google ile giriş tamamlanamadı. Tekrar dene veya e-posta ile '
        'giriş yap.';
  }
  if (error is FirebaseException) {
    return switch (error.code) {
      // Hangi bilginin yanlış olduğu söylenmez.
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => 'E-posta veya şifre hatalı.',
      'invalid-email' => 'Geçerli bir e-posta adresi yaz.',
      'email-already-in-use' =>
        'Bu e-posta ile kayıt açılamadı. Giriş yapmayı veya şifreni '
            'sıfırlamayı dene.',
      'weak-password' => 'Daha güçlü bir şifre belirle.',
      'verification-session-ended' ||
      'user-token-expired' ||
      'invalid-user-token' => 'Oturumun sona erdi. Tekrar giriş yap.',
      'requires-recent-login' =>
        'Güvenlik için çıkış yapıp tekrar giriş yapman gerekiyor.',
      'user-disabled' => 'Bu hesap kullanıma kapatılmış.',
      'too-many-requests' =>
        'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.',
      'network-request-failed' || 'unavailable' => _noConnection,
      'account-exists-with-different-credential' =>
        'Bu e-posta farklı bir giriş yöntemiyle kayıtlı. O yöntemle giriş yap.',
      'popup-blocked' =>
        'Tarayıcı giriş penceresini engelledi. Açılır pencerelere izin ver.',
      'operation-not-allowed' ||
      'unauthorized-domain' => 'Bu giriş yöntemi henüz etkin değil.',
      // Misafir de görebilir; bu yüzden çıkış yapması istenmez.
      'permission-denied' =>
        'Bu bilgilere erişim izni yok. Biraz sonra tekrar dene.',
      _ => 'İşlem tamamlanamadı. Tekrar dene.',
    };
  }
  return 'İşlem tamamlanamadı. Tekrar dene.';
}
