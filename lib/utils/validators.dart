// Form alanlarının doğrulama kuralları. Her fonksiyon hata varsa mesajı,
// değer geçerliyse null döndürür (TextFormField bu kuralı bekler).
final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
// \p{L} her alfabedeki harfi kapsar (ç, ğ, é, ...); rakam ve simge içermez.
final _namePart = RegExp(r"^[\p{L}\p{M}.'’-]+$", unicode: true);
final _letter = RegExp(r'\p{L}', unicode: true);

const minPasswordLength = 8;

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'E-posta alanını doldur.';
  if (!_emailPattern.hasMatch(email)) return 'Geçerli bir e-posta adresi yaz.';
  return null;
}

// Girişte yalnızca boş olmaması istenir; uzunluk kuralı kayıtta uygulanır.
String? validatePassword(String? value) {
  if (value == null || value.isEmpty) return 'Şifre alanını doldur.';
  return null;
}

String? validateNewPassword(String? value) {
  if (value == null || value.isEmpty) return 'Şifre alanını doldur.';
  if (value.length < minPasswordLength) {
    return 'Şifre en az $minPasswordLength karakter olmalı.';
  }
  return null;
}

String? validatePasswordRepeat(String? value, String password) {
  if (value == null || value.isEmpty) return 'Şifreni tekrar yaz.';
  if (value != password) return 'Şifreler eşleşmiyor.';
  return null;
}

String? validateFullName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Ad soyad alanını doldur.';
  if (name.length > 80) return 'Ad soyad en fazla 80 karakter olabilir.';
  final parts = name.split(RegExp(r'\s+'));
  final valid = parts.every(
    (part) => _namePart.hasMatch(part) && _letter.hasMatch(part),
  );
  if (parts.length < 2 || !valid) {
    return 'Adını ve soyadını harflerle yaz.';
  }
  return null;
}

String? validateDepartment(String? value) {
  final department = value?.trim() ?? '';
  if (department.length < 2) return 'Bölüm alanını doldur.';
  if (department.length > 100) return 'Bölüm en fazla 100 karakter olabilir.';
  return null;
}

const maxInterests = 10;
const maxInterestLength = 40;

// "Müzik, Spor" gibi virgülle ayrılmış metni listeye çevirir.
List<String> parseInterests(String value) => value
    .split(',')
    .map((interest) => interest.trim())
    .where((interest) => interest.isNotEmpty)
    .toSet()
    .toList();

String? validateInterests(String? value) {
  final interests = parseInterests(value ?? '');
  if (interests.length > maxInterests) {
    return 'En fazla $maxInterests ilgi alanı yazabilirsin.';
  }
  if (interests.any((interest) => interest.length > maxInterestLength)) {
    return 'Her ilgi alanı en fazla $maxInterestLength karakter olabilir.';
  }
  return null;
}
