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

// Zorunlu metin alanı: en az ve en çok karakter sınırı.
String? validateText(
  String? value,
  String label, {
  int min = 1,
  int max = 200,
}) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return '$label alanını doldur.';
  if (text.length < min) return '$label en az $min karakter olmalı.';
  if (text.length > max) return '$label en fazla $max karakter olabilir.';
  return null;
}

String? validateOptionalText(String? value, String label, {int max = 200}) {
  final text = value?.trim() ?? '';
  if (text.length > max) return '$label en fazla $max karakter olabilir.';
  return null;
}

String? validateLink(String? value, {bool required = true}) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return required ? 'Bağlantı alanını doldur.' : null;
  final link = Uri.tryParse(text);
  if (link == null ||
      link.scheme != 'https' ||
      link.host.isEmpty ||
      text.contains(' ') ||
      text.length > 300) {
    return 'https:// ile başlayan geçerli bir bağlantı yaz.';
  }
  return null;
}

String? validateEventRange(DateTime? start, DateTime? end) {
  if (start == null || end == null) return 'Başlangıç ve bitiş zamanını seç.';
  if (!end.isAfter(start)) return 'Bitiş, başlangıçtan sonra olmalı.';
  return null;
}
