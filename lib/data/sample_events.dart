import '../models/campus_event.dart';

final sampleEvents = List<CampusEvent>.unmodifiable([
  CampusEvent(
    title: 'Flutter ile İlk Uygulaman',
    club: 'Yazılım ve Teknoloji Topluluğu',
    category: EventCategory.technology,
    startsAt: DateTime(2027, 3, 12, 14),
    venue: 'Evliya Çelebi Yerleşkesi · Bilgisayar Laboratuvarı',
    description:
        'Dart ve Flutter ile ilk ekranını oluştur. Atölyede arayüz '
        'bileşenlerini bir araya getirip iki ekran arasında geçiş yapacağız. '
        'Başlangıç seviyesindeki öğrenciler katılabilir.',
  ),
  CampusEvent(
    title: 'Kampüs Fotoğraf Yürüyüşü',
    club: 'Fotoğrafçılık Topluluğu',
    category: EventCategory.arts,
    startsAt: DateTime(2027, 3, 15, 16, 30),
    venue: 'Evliya Çelebi Yerleşkesi · Kütüphane önü',
    description:
        'Kampüste kısa bir rotada ışık, kadraj ve perspektif '
        'üzerine denemeler yapacağız. Fotoğraf makinesi veya telefonunla '
        'katılabilirsin.',
  ),
  CampusEvent(
    title: 'Bahar Voleybol Buluşması',
    club: 'Spor Topluluğu',
    category: EventCategory.sports,
    startsAt: DateTime(2027, 3, 19, 17),
    venue: 'Evliya Çelebi Yerleşkesi · Kapalı Spor Salonu',
    description:
        'Isınma ve kısa pas çalışmasının ardından karma takımlarla '
        'dostluk maçları oynayacağız. Spor ayakkabını ve suyunu getirebilirsin.',
  ),
]);
