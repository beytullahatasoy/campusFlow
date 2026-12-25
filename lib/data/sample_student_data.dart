import '../models/club.dart';
import '../models/user_profile.dart';
import 'sample_events.dart';
import 'student_data.dart';

StudentData sampleStudentData(DateTime now) => StudentData(
  clubs: [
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
  ],
  events: sampleEvents(now),
  profile: UserProfile(
    uid: 'ornek-ogrenci',
    displayName: 'Deniz Kaya',
    department: 'Bilgisayar Mühendisliği',
    year: 2,
    interests: const ['Mobil geliştirme', 'Fotoğrafçılık', 'Voleybol'],
    createdAt: now.toUtc().subtract(const Duration(days: 30)),
  ),
  registeredEventIds: const ['flutter-atolyesi', 'fotograf-sergisi'],
  joinedClubIds: const ['yazilim'],
);
