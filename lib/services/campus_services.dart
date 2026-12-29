import 'club_service.dart';
import 'event_service.dart';
import 'favorite_service.dart';
import 'membership_service.dart';
import 'registration_service.dart';
import 'report_service.dart';
import 'task_service.dart';

// Ekranlara tek tek parametre vermek yerine servisler tek nesnede taşınır.
class CampusServices {
  const CampusServices({
    required this.clubs,
    required this.memberships,
    required this.events,
    required this.favorites,
    required this.tasks,
    required this.registrations,
    required this.reports,
  });

  final ClubService clubs;
  final MembershipService memberships;
  final EventService events;
  final FavoriteService favorites;
  final TaskService tasks;
  final RegistrationService registrations;
  final ReportService reports;
}
