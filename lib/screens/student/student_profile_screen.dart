import 'package:flutter/material.dart';

import '../../data/student_data.dart';
import '../../models/campus_event.dart';
import '../../models/club.dart';
import '../../models/favorites.dart';
import '../../models/user_profile.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/club_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/event_card.dart';
import '../../widgets/student_page.dart';
import '../../widgets/user_avatar.dart';

enum StudentCollection {
  clubs('Topluluklarım', Icons.groups_outlined, 'Onaylı üyeliklerin'),
  registrations(
    'Katılımlarım',
    Icons.event_available_outlined,
    'Kayıtlı etkinliklerin ve yoklama',
  ),
  favorites('Favorilerim', Icons.favorite_border, 'Beğendiğin etkinlikler'),
  tasks(
    'Görevlerim',
    Icons.checklist_rounded,
    'Sana atanan hazırlık görevleri',
  );

  const StudentCollection(this.label, this.icon, this.summary);
  final String label;
  final IconData icon;
  final String summary;
}

class StudentProfileScreen extends StatelessWidget {
  const StudentProfileScreen({
    required this.data,
    required this.onCollection,
    this.photoUrl,
    this.onEditProfile,
    this.onOpenSettings,
    this.onSignOut,
    this.onManageClub,
    this.onClubRequest,
    this.onAdmin,
    super.key,
  });

  final StudentData data;
  final ValueChanged<StudentCollection> onCollection;
  // Yönetici olunan topluluklar için panel açar.
  final ValueChanged<Club>? onManageClub;
  final VoidCallback? onClubRequest;
  // Yalnız sistem yöneticisine verilir.
  final VoidCallback? onAdmin;
  final String? photoUrl;
  final VoidCallback? onEditProfile;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final profile = data.profile;
    final identity = AppCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: UserAvatar(
                name: profile.displayName,
                photoUrl: photoUrl,
                radius: 40,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              profile.displayName,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              '${profile.department} · ${UserProfile.yearName(profile.year)}',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              profile.university,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.muted),
            ),
            const SizedBox(height: 2),
            Text(
              profile.email,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.muted),
            ),
            if (profile.interests.isNotEmpty) ...[
              const SizedBox(height: 16),
              Semantics(
                label: 'İlgi alanları',
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final interest in profile.interests)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppTheme.navyTint,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          child: Text(
                            interest,
                            style: const TextStyle(color: AppTheme.navy),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            if (onEditProfile != null) ...[
              const SizedBox(height: 18),
              AppButton(
                label: 'Profili düzenle',
                leading: const Icon(Icons.edit_outlined, size: 18),
                onPressed: onEditProfile,
              ),
            ],
          ],
        ),
      ),
    );
    final menu = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onAdmin != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              child: ListTile(
                leading: const Icon(
                  Icons.admin_panel_settings_outlined,
                  color: AppTheme.navy,
                ),
                title: const Text('Sistem yönetimi'),
                subtitle: const Text('Başkanlık başvuruları'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: onAdmin,
              ),
            ),
          ),
        if (onManageClub != null)
          for (final club in data.clubs.where(
            (club) => club.adminUids.contains(profile.uid),
          ))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                child: ListTile(
                  leading: const Icon(
                    Icons.dashboard_outlined,
                    color: AppTheme.navy,
                  ),
                  title: const Text('Yönetim paneli'),
                  subtitle: Text(club.name),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => onManageClub!(club),
                ),
              ),
            ),
        AppCard(
          child: Column(
            children: [
              for (final collection in StudentCollection.values)
                ListTile(
                  leading: Icon(collection.icon, color: AppTheme.navy),
                  title: Text(collection.label),
                  subtitle: Text(collection.summary),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => onCollection(collection),
                ),
              if (onClubRequest != null)
                ListTile(
                  leading: const Icon(
                    Icons.badge_outlined,
                    color: AppTheme.navy,
                  ),
                  title: const Text('Başkanlık başvurusu'),
                  subtitle: const Text('Topluluk yönetmek için'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onClubRequest,
                ),
              if (onOpenSettings != null) ...[
                const Divider(height: 1, color: AppTheme.border),
                ListTile(
                  leading: const Icon(
                    Icons.settings_outlined,
                    color: AppTheme.navy,
                  ),
                  title: const Text('Hesap ayarları'),
                  subtitle: const Text('Giriş yöntemi ve şifre'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenSettings,
                ),
              ],
            ],
          ),
        ),
        if (onSignOut != null) ...[
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onSignOut,
            style: OutlinedButton.styleFrom(foregroundColor: AppTheme.red),
            icon: const Icon(Icons.logout),
            label: const Text('Çıkış yap'),
          ),
        ],
      ],
    );

    return StudentPage(
      title: 'Profil',
      maxWidth: 940,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 720) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [identity, const SizedBox(height: 16), menu],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: identity),
              const SizedBox(width: 24),
              Expanded(child: menu),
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
  final Favorites favorites;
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
              'Etkinliklerdeki kalp simgesine dokunarak favorilerine '
              'ekleyebilirsin.',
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
            favorites: favorites,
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
