import 'package:flutter/material.dart';

import '../../models/campus_event.dart';
import '../../models/club.dart';
import '../../models/favorites.dart';
import '../../models/user_profile.dart';
import '../../services/club_service.dart';
import '../../services/follow_service.dart';
import '../../services/membership_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/club_card.dart';
import '../../widgets/club_load_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/event_card.dart';
import '../../widgets/follow_button.dart';
import '../../widgets/student_page.dart';
import 'club_membership_card.dart';

class ClubDetailScreen extends StatefulWidget {
  const ClubDetailScreen({
    required this.club,
    required this.events,
    required this.now,
    required this.onEvent,
    required this.favorites,
    this.clubService,
    this.membershipService,
    this.profile,
    this.onManage,
    this.followService,
    this.onSignIn,
    super.key,
  });

  final Club club;
  final Iterable<CampusEvent> events;
  final DateTime now;
  final ValueChanged<CampusEvent> onEvent;
  final Favorites favorites;
  final ClubService? clubService;
  final MembershipService? membershipService;
  final UserProfile? profile;
  final ValueChanged<Club>? onManage;
  final FollowService? followService;
  final VoidCallback? onSignIn;

  @override
  State<ClubDetailScreen> createState() => _ClubDetailScreenState();
}

class _ClubDetailScreenState extends State<ClubDetailScreen> {
  late Stream<Club?>? _club = widget.clubService?.watchClub(widget.club.id);

  @override
  Widget build(BuildContext context) {
    final stream = _club;
    return Scaffold(
      appBar: AppBar(title: const Text('Topluluk detayı')),
      body: StudentPage(
        maxWidth: 720,
        child: stream == null
            ? _details(context, widget.club)
            : StreamBuilder<Club?>(
                stream: stream,
                builder: (context, snapshot) {
                  if (snapshot.hasError ||
                      snapshot.connectionState == ConnectionState.waiting) {
                    return ClubLoadState(
                      error: snapshot.error,
                      onRetry: () => setState(
                        () => _club = widget.clubService!.watchClub(
                          widget.club.id,
                        ),
                      ),
                    );
                  }
                  final club = snapshot.data;
                  return club == null
                      ? const EmptyState(message: 'Topluluk bulunamadı.')
                      : _details(context, club);
                },
              ),
      ),
    );
  }

  Widget _details(BuildContext context, Club club) {
    final service = widget.membershipService;
    final profile = widget.profile;
    final manage = widget.onManage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClubMark(category: club.category, size: 62),
                const SizedBox(height: 16),
                Text(
                  EventCategory.labelOf(club.category),
                  style: const TextStyle(
                    color: AppTheme.red,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  club.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  club.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 18),
                const Text(
                  'İletişim',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SelectableText(club.contact),
              ],
            ),
          ),
        ),
        if (widget.onSignIn case final signIn?) ...[
          const SizedBox(height: 14),
          AppButton(label: 'Üye ol veya takip et', onPressed: signIn),
        ],
        if (widget.followService case final follows? when profile != null) ...[
          const SizedBox(height: 14),
          FollowButton(clubId: club.id, userId: profile.uid, service: follows),
        ],
        if (service != null && profile != null) ...[
          const SizedBox(height: 14),
          ClubMembershipCard(
            clubId: club.id,
            profile: profile,
            service: service,
          ),
        ],
        if (manage != null &&
            profile != null &&
            club.adminUids.contains(profile.uid)) ...[
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: 'Topluluğu yönet',
              outlined: true,
              onPressed: () => manage(club),
            ),
          ),
        ],
        const SizedBox(height: 24),
        const SectionHeading('Yayımlanan etkinlikler'),
        const SizedBox(height: 12),
        if (widget.events.isEmpty)
          const EmptyState(message: 'Bu topluluğun yayımlanan etkinliği yok.')
        else
          for (final event in widget.events)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: EventCard(
                event: event,
                clubName: club.name,
                now: widget.now,
                favorites: widget.favorites,
                compact: true,
                onTap: () => widget.onEvent(event),
              ),
            ),
      ],
    );
  }
}
