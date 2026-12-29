import 'club_service.dart';
import 'event_service.dart';
import 'favorite_service.dart';
import 'membership_service.dart';

// Ekranlara tek tek parametre vermek yerine servisler tek nesnede taşınır.
class CampusServices {
  const CampusServices({
    required this.clubs,
    required this.memberships,
    required this.events,
    required this.favorites,
  });

  final ClubService clubs;
  final MembershipService memberships;
  final EventService events;
  final FavoriteService favorites;
}
