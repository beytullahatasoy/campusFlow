import 'package:flutter/material.dart';

import '../../models/club.dart';
import '../../models/membership.dart';
import '../../services/club_service.dart';
import '../../services/membership_service.dart';
import '../../utils/error_messages.dart';
import '../../utils/slow_write.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/club_load_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/student_page.dart';
import 'club_edit_screen.dart';

class ClubMembersScreen extends StatefulWidget {
  const ClubMembersScreen({
    required this.club,
    required this.clubs,
    required this.memberships,
    super.key,
  });

  final Club club;
  final ClubService clubs;
  final MembershipService memberships;

  @override
  State<ClubMembersScreen> createState() => _ClubMembersScreenState();
}

class _ClubMembersScreenState extends State<ClubMembersScreen> {
  late Stream<List<Membership>> _watch = widget.memberships.watchForClub(
    widget.club.id,
  );
  final _busyUsers = <String>{};

  Future<void> _changeStatus(Membership item, MembershipStatus status) async {
    if (_busyUsers.contains(item.userId)) return;
    setState(() => _busyUsers.add(item.userId));
    try {
      await waitForWrite(
        context,
        widget.memberships.changeStatus(item, status),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage(error))));
      }
    } finally {
      if (mounted) setState(() => _busyUsers.remove(item.userId));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Topluluk yönetimi')),
    body: StudentPage(
      maxWidth: 800,
      title: widget.club.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: 'Topluluk profilini düzenle',
              outlined: true,
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => StreamBuilder<Club?>(
                    stream: widget.clubs.watchClub(widget.club.id),
                    builder: (context, snapshot) {
                      if (snapshot.hasError ||
                          snapshot.connectionState == ConnectionState.waiting) {
                        return Scaffold(
                          appBar: AppBar(
                            title: const Text('Topluluğu düzenle'),
                          ),
                          body: StudentPage(
                            child: ClubLoadState(error: snapshot.error),
                          ),
                        );
                      }
                      final club = snapshot.data;
                      if (club == null) {
                        return Scaffold(
                          appBar: AppBar(
                            title: const Text('Topluluğu düzenle'),
                          ),
                          body: const StudentPage(
                            child: EmptyState(message: 'Topluluk bulunamadı.'),
                          ),
                        );
                      }
                      return ClubEditScreen(club: club, service: widget.clubs);
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          StreamBuilder<List<Membership>>(
            stream: _watch,
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.hasError) {
                return ClubLoadState(
                  error: snapshot.error,
                  onRetry: () => setState(() {
                    _watch = widget.memberships.watchForClub(widget.club.id);
                  }),
                );
              }
              final members = snapshot.requireData;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _section(
                    'Bekleyen başvurular',
                    members.where(
                      (item) => item.status == MembershipStatus.pending,
                    ),
                    'Bekleyen başvuru yok.',
                  ),
                  const SizedBox(height: 22),
                  _section(
                    'Onaylı üyeler',
                    members.where(
                      (item) => item.status == MembershipStatus.approved,
                    ),
                    'Henüz onaylı üye yok.',
                  ),
                ],
              );
            },
          ),
        ],
      ),
    ),
  );

  Widget _section(String title, Iterable<Membership> rows, String empty) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeading(title),
          const SizedBox(height: 8),
          if (rows.isEmpty)
            EmptyState(message: empty)
          else
            for (final row in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _memberCard(row),
              ),
        ],
      );

  Widget _memberCard(Membership row) {
    final busy = _busyUsers.contains(row.userId);
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              row.displayName,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (row.status == MembershipStatus.pending) ...[
                  AppButton(
                    label: 'Onayla',
                    onPressed: busy
                        ? null
                        : () => _changeStatus(row, MembershipStatus.approved),
                  ),
                  AppButton(
                    label: 'Reddet',
                    outlined: true,
                    onPressed: busy
                        ? null
                        : () => _changeStatus(row, MembershipStatus.rejected),
                  ),
                ] else
                  AppButton(
                    label: 'Üyeliği sonlandır',
                    outlined: true,
                    onPressed: busy
                        ? null
                        : () => _changeStatus(row, MembershipStatus.removed),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
