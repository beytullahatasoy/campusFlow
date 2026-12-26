import 'package:campus_flow/data/sample_clubs.dart';
import 'package:campus_flow/data/sample_events.dart';
import 'package:campus_flow/data/student_data.dart';
import 'package:campus_flow/models/user_profile.dart';

// Yalnızca testlerde kullanılan hayali öğrenci.
StudentData sampleStudentData(DateTime now) => StudentData(
  clubs: sampleClubs(),
  events: sampleEvents(now),
  profile: UserProfile(
    uid: 'ornek-ogrenci',
    email: 'deniz@example.org',
    displayName: 'Deniz Kaya',
    department: 'Bilgisayar Mühendisliği',
    year: 2,
    interests: const ['Mobil geliştirme', 'Fotoğrafçılık', 'Voleybol'],
    createdAt: now.toUtc().subtract(const Duration(days: 30)),
  ),
  registeredEventIds: const ['flutter-atolyesi', 'fotograf-sergisi'],
  joinedClubIds: const ['yazilim'],
);
