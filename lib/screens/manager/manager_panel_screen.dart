import 'package:flutter/material.dart';

import '../../models/club.dart';
import '../../services/campus_services.dart';
import '../../widgets/app_card.dart';
import '../../widgets/student_page.dart';
import 'club_events_screen.dart';
import 'club_members_screen.dart';
import 'club_stats_view.dart';

// Yetkili topluluğun yönetim girişi. Menüyü görmek yetki vermez; her işlem
// Security Rules tarafından ayrıca denetlenir.
class ManagerPanelScreen extends StatelessWidget {
  const ManagerPanelScreen({
    required this.club,
    required this.services,
    super.key,
  });

  final Club club;
  final CampusServices services;

  void _open(BuildContext context, Widget screen) =>
      Navigator.of(context)
          .push<void>(MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Yönetim paneli')),
    body: StudentPage(
      maxWidth: 800,
      title: club.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.groups_outlined),
                  title: const Text('Üyeler'),
                  subtitle: const Text('Başvurular ve topluluk profili'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _open(
                    context,
                    ClubMembersScreen(
                      club: club,
                      clubs: services.clubs,
                      memberships: services.memberships,
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.local_activity_outlined),
                  title: const Text('Etkinliklerim'),
                  subtitle: const Text('Taslak, yayında ve geçmiş'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _open(
                    context,
                    ClubEventsScreen(club: club, services: services),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeading('Özet'),
          const SizedBox(height: 10),
          ClubStatsView(clubId: club.id, services: services),
        ],
      ),
    ),
  );
}
