import 'package:flutter/material.dart';

import '../../models/club.dart';
import '../../models/membership.dart';
import '../../services/club_service.dart';
import '../../services/membership_service.dart';
import '../../widgets/club_card.dart';
import '../../widgets/club_load_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/student_page.dart';

class MyClubsScreen extends StatefulWidget {
  const MyClubsScreen({
    required this.userId,
    required this.clubs,
    required this.memberships,
    required this.onClub,
    super.key,
  });

  final String userId;
  final ClubService clubs;
  final MembershipService memberships;
  final ValueChanged<Club> onClub;

  @override
  State<MyClubsScreen> createState() => _MyClubsScreenState();
}

class _MyClubsScreenState extends State<MyClubsScreen> {
  late Stream<List<Membership>> _memberships = widget.memberships.watchForUser(
    widget.userId,
  );
  late Stream<List<Club>> _clubs = widget.clubs.watchAll();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Topluluklarım')),
    body: StudentPage(
      maxWidth: 720,
      child: StreamBuilder<List<Membership>>(
        stream: _memberships,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.hasError) {
            return ClubLoadState(
              error: snapshot.error,
              onRetry: () => setState(() {
                _memberships = widget.memberships.watchForUser(widget.userId);
              }),
            );
          }
          final joined = {
            for (final item in snapshot.requireData)
              if (item.status == MembershipStatus.approved) item.clubId,
          };
          return StreamBuilder<List<Club>>(
            stream: _clubs,
            builder: (context, clubs) {
              if (!clubs.hasData || clubs.hasError) {
                return ClubLoadState(
                  error: clubs.error,
                  onRetry: () =>
                      setState(() => _clubs = widget.clubs.watchAll()),
                );
              }
              final matches = clubs.requireData.where(
                (club) => joined.contains(club.id),
              );
              if (matches.isEmpty) {
                return const EmptyState(
                  message: 'Henüz onaylanmış üyeliğin yok.',
                  icon: Icons.groups_outlined,
                );
              }
              return Column(
                children: [
                  for (final club in matches)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ClubCard(
                        club: club,
                        onTap: () => widget.onClub(club),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    ),
  );
}
