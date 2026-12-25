import '../models/campus_event.dart';
import '../models/club.dart';
import '../models/user_profile.dart';

class StudentData {
  StudentData({
    required Iterable<Club> clubs,
    required Iterable<CampusEvent> events,
    required this.profile,
    Iterable<String> registeredEventIds = const [],
    Iterable<String> joinedClubIds = const [],
  }) : clubs = List.unmodifiable(clubs),
       events = List.unmodifiable(
         events.where((event) => event.status != EventStatus.draft).toList()
           ..sort((a, b) => a.startsAt.compareTo(b.startsAt)),
       ),
       registeredEventIds = Set.unmodifiable(registeredEventIds),
       joinedClubIds = Set.unmodifiable(joinedClubIds);

  final List<Club> clubs;
  final List<CampusEvent> events;
  final UserProfile profile;
  final Set<String> registeredEventIds;
  final Set<String> joinedClubIds;

  String clubName(String clubId) {
    for (final club in clubs) {
      if (club.id == clubId) return club.name;
    }
    return 'Topluluk bilgisi yok';
  }
}
