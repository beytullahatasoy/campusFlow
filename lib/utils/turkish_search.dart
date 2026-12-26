// Arama için metni sadeleştirir: büyük/küçük harf ve Türkçe karakter farkı
// ortadan kalkar. Böylece "fotograf" araması "Fotoğraf" metnini bulur.
const _plainLetters = {
  'ç': 'c',
  'ğ': 'g',
  'ı': 'i',
  'ö': 'o',
  'ş': 's',
  'ü': 'u',
  'â': 'a',
  'î': 'i',
  'û': 'u',
};

String turkishSearchKey(String value) {
  // Dart'ın toLowerCase() metodu "İ" harfini iki karaktere çevirdiği için
  // önce elle "i" yapıyoruz.
  var key = value.trim().replaceAll('İ', 'i').toLowerCase();
  _plainLetters.forEach((turkish, plain) {
    key = key.replaceAll(turkish, plain);
  });
  return key;
}

// Aranan metin, verilen alanlardan herhangi birinde geçiyor mu?
bool matchesSearch(String query, Iterable<String> fields) {
  final key = turkishSearchKey(query);
  return fields.any((field) => turkishSearchKey(field).contains(key));
}
