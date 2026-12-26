import '../models/club.dart';

// Topluluk modülü hazır olana kadar kullanılan örnek topluluklar.
List<Club> sampleClubs() => [
  Club(
    id: 'yazilim',
    name: 'Yazılım ve Teknoloji Topluluğu',
    description:
        'Atölyeler, öğrenci projeleri ve teknoloji sohbetleriyle '
        'birlikte öğreniyor, üretiyor ve deneyimlerimizi paylaşıyoruz.',
    category: 'technology',
    contact: 'yazilim@example.org',
  ),
  Club(
    id: 'fotograf',
    name: 'Fotoğrafçılık Topluluğu',
    description:
        'Kampüs yürüyüşlerinde ve fotoğraf atölyelerinde ışığı, '
        'kadrajı ve görsel hikâye anlatımını keşfediyoruz.',
    category: 'arts',
    contact: 'fotograf@example.org',
  ),
  Club(
    id: 'spor',
    name: 'Spor Topluluğu',
    description:
        'Farklı branşlarda kampüs buluşmaları, takım antrenmanları '
        've dostluk maçları düzenliyoruz.',
    category: 'sports',
    contact: 'spor@example.org',
  ),
];
