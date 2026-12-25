import '../models/campus_event.dart';
import '../utils/campus_date.dart';

List<CampusEvent> sampleEvents(DateTime now) {
  final today = campusDay(now);

  DateTime at(int offset, int hour, [int minute = 0]) => DateTime.utc(
    today.year,
    today.month,
    today.day + offset,
    hour - 3,
    minute,
  );

  CampusEvent event({
    required String id,
    required String clubId,
    required String title,
    required String description,
    required String category,
    required DateTime startsAt,
    required String venue,
    EventType type = EventType.physical,
    EventStatus status = EventStatus.published,
    bool outdoor = false,
    String? speaker,
  }) {
    return CampusEvent(
      id: id,
      clubId: clubId,
      title: title,
      description: description,
      category: category,
      startsAt: startsAt,
      endsAt: startsAt.add(const Duration(hours: 2)),
      type: type,
      venue: venue,
      status: status,
      createdAt: at(-21, 10),
      outdoor: outdoor,
      speaker: speaker,
    );
  }

  return [
    event(
      id: 'flutter-atolyesi',
      clubId: 'yazilim',
      title: 'Flutter ile İlk Uygulaman',
      category: 'technology',
      startsAt: at(1, 14),
      venue: 'Evliya Çelebi Yerleşkesi · Bilgisayar Laboratuvarı',
      description:
          'Dart ve Flutter ile ilk ekranını oluştur. Atölyede arayüz '
          'bileşenlerini bir araya getirip iki ekran arasında geçiş yapacağız. '
          'Başlangıç seviyesindeki öğrenciler katılabilir.',
      speaker: 'Topluluk atölye ekibi',
    ),
    event(
      id: 'fotograf-yuruyusu',
      clubId: 'fotograf',
      title: 'Kampüs Fotoğraf Yürüyüşü',
      category: 'arts',
      startsAt: at(3, 16, 30),
      venue: 'Evliya Çelebi Yerleşkesi · Kütüphane önü',
      description:
          'Kampüste kısa bir rotada ışık, kadraj ve perspektif '
          'üzerine denemeler yapacağız. Fotoğraf makinesi veya telefonunla '
          'katılabilirsin.',
      outdoor: true,
    ),
    event(
      id: 'voleybol-bulusmasi',
      clubId: 'spor',
      title: 'Bahar Voleybol Buluşması',
      category: 'sports',
      startsAt: at(5, 17),
      venue: 'Evliya Çelebi Yerleşkesi · Kapalı Spor Salonu',
      description:
          'Isınma ve kısa pas çalışmasının ardından karma takımlarla '
          'dostluk maçları oynayacağız. Spor ayakkabını ve suyunu getirebilirsin.',
    ),
    event(
      id: 'arayuz-sohbeti',
      clubId: 'yazilim',
      title: 'Arayüz Tasarımı Sohbeti',
      category: 'technology',
      startsAt: at(8, 19),
      venue: 'https://example.org/kampus-sohbeti',
      description:
          'Öğrenci projelerinden örneklerle erişilebilir ve okunaklı '
          'arayüzleri tartışacağız.',
      type: EventType.online,
    ),
    event(
      id: 'fotograf-sergisi',
      clubId: 'fotograf',
      title: 'Kampüsten Kareler Sergisi',
      category: 'arts',
      startsAt: at(-5, 15),
      venue: 'Kültür Merkezi · Fuaye',
      description:
          'Öğrencilerin kampüs yaşamını belgeleyen fotoğrafları sergilendi.',
      status: EventStatus.completed,
    ),
    event(
      id: 'acik-hava-antrenmani',
      clubId: 'spor',
      title: 'Açık Hava Antrenmanı',
      category: 'sports',
      startsAt: at(7, 17),
      venue: 'Evliya Çelebi Yerleşkesi · Açık Spor Alanı',
      description: 'Açık spor alanındaki antrenman programdan çıkarıldı.',
      status: EventStatus.cancelled,
      outdoor: true,
    ),
  ];
}
