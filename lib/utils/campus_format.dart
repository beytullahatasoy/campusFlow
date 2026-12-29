import 'campus_date.dart';

const shortMonths = [
  'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', //
  'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara',
];

// Etkinlik saatini kampüs saatiyle "14:00" biçiminde yazar.
String campusClock(DateTime instant) {
  final time = campusTime(instant);
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(time.hour)}:${two(time.minute)}';
}

// "Ayşe Nur Yılmaz" → "AY". Küçük "i" Türkçe kurala göre "İ" olur.
String initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'))
    ..removeWhere((part) => part.isEmpty);
  if (parts.isEmpty) return '';
  final letters = [parts.first, if (parts.length > 1) parts.last];
  return letters
      .map((part) => part.substring(0, 1).replaceAll('i', 'İ').toUpperCase())
      .join();
}

// "11.03.2027 14:00" biçiminde kampüs saati.
String campusDateTime(DateTime instant) {
  final time = campusTime(instant);
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(time.day)}.${two(time.month)}.${time.year} '
      '${campusClock(instant)}';
}

// "11.03.2027" biçiminde kampüs tarihi.
String campusDate(DateTime instant) => campusDateTime(instant).split(' ').first;
