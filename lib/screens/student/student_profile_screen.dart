import 'package:flutter/material.dart';

import '../../data/student_data.dart';
import '../../models/campus_event.dart';
import '../../models/club.dart';
import '../../models/user_profile.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/club_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/event_card.dart';
import '../../widgets/student_page.dart';

enum StudentCollection {
  clubs('Topluluklarım', Icons.groups_outlined),
  registrations('Katılımlarım', Icons.event_available_outlined),
  favorites('Favorilerim', Icons.bookmark_border),
  tasks('Görevlerim', Icons.checklist_rounded);

  const StudentCollection(this.label, this.icon);
  final String label;
  final IconData icon;
}

class StudentProfileScreen extends StatelessWidget {
  const StudentProfileScreen({
    required this.data,
    required this.onCollection,
    this.onEditProfile,
    this.onSignOut,
    super.key,
  });

  final StudentData data;
  final ValueChanged<StudentCollection> onCollection;
  final VoidCallback? onEditProfile;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final profile = data.profile;
    final identity = AppCard(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(
              backgroundColor: AppTheme.mutedGold,
              foregroundColor: AppTheme.navy,
              radius: 28,
              child: Icon(Icons.person_outline_rounded, size: 30),
            ),
            const SizedBox(height: 16),
            Text(
              profile.displayName,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              '${profile.department} · ${UserProfile.yearName(profile.year)}',
              style: const TextStyle(color: AppTheme.muted),
            ),
            const SizedBox(height: 5),
            Text(profile.university),
            const SizedBox(height: 5),
            Text(profile.email, style: const TextStyle(color: AppTheme.muted)),
            if (profile.interests.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text(
                'İlgi alanları',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final interest in profile.interests)
                    Chip(
                      label: Text(interest),
                      backgroundColor: AppTheme.canvas,
                      side: const BorderSide(color: AppTheme.border),
                    ),
                ],
              ),
            ],
            if (onEditProfile != null) ...[
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  label: 'Profili düzenle',
                  onPressed: onEditProfile,
                ),
              ),
            ],
            if (onSignOut != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  label: 'Çıkış yap',
                  outlined: true,
                  onPressed: onSignOut,
                ),
              ),
            ],
          ],
        ),
      ),
    );
    final collections = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final collection in StudentCollection.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              onTap: () => onCollection(collection),
              child: ListTile(
                leading: Icon(collection.icon, color: AppTheme.navy),
                title: Text(collection.label),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: AppTheme.navy,
                ),
              ),
            ),
          ),
      ],
    );

    return StudentPage(
      title: 'Profil',
      description: 'Hesap bilgilerin',
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 720) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [identity, const SizedBox(height: 22), collections],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: identity),
              const SizedBox(width: 24),
              Expanded(child: collections),
            ],
          );
        },
      ),
    );
  }
}

class ProfileCollectionScreen extends StatelessWidget {
  const ProfileCollectionScreen({
    required this.collection,
    required this.data,
    required this.now,
    required this.favorites,
    required this.onEvent,
    required this.onClub,
    super.key,
  });

  final StudentCollection collection;
  final StudentData data;
  final DateTime now;
  final ValueNotifier<Set<String>> favorites;
  final ValueChanged<CampusEvent> onEvent;
  final ValueChanged<Club> onClub;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(collection.label)),
      body: StudentPage(
        child: switch (collection) {
          StudentCollection.clubs => _cards(
            data.clubs
                .where((club) => data.joinedClubIds.contains(club.id))
                .map((club) => ClubCard(club: club, onTap: () => onClub(club))),
            'Topluluk üyeliği henüz açılmadı.',
          ),
          StudentCollection.registrations => _events(
            data.registeredEventIds,
            'Etkinlik kaydı henüz açılmadı.',
          ),
          StudentCollection.favorites => ValueListenableBuilder<Set<String>>(
            valueListenable: favorites,
            builder: (context, ids, _) => _events(
              ids,
              'Bir etkinliğin detayından favorilerine ekleyebilirsin. Favoriler '
              'şimdilik uygulama kapanınca silinir.',
            ),
          ),
          StudentCollection.tasks => const EmptyState(
            message: 'Görev takibi henüz açılmadı.',
            icon: Icons.checklist_rounded,
          ),
        },
      ),
    );
  }

  Widget _events(Set<String> ids, String emptyMessage) => _cards(
    data.events
        .where((event) => ids.contains(event.id))
        .map(
          (event) => EventCard(
            event: event,
            clubName: data.clubName(event.clubId),
            now: now,
            compact: true,
            onTap: () => onEvent(event),
          ),
        ),
    emptyMessage,
  );

  Widget _cards(Iterable<Widget> cards, String emptyMessage) {
    if (cards.isEmpty) {
      return EmptyState(message: emptyMessage, icon: collection.icon);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final card in cards)
          Padding(padding: const EdgeInsets.only(bottom: 10), child: card),
      ],
    );
  }
}
