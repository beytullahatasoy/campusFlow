import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/student_data.dart';
import '../../models/campus_event.dart';
import '../../models/club.dart';
import '../../models/favorites.dart';
import '../../services/club_service.dart';
import '../../services/membership_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/brand_mark.dart';
import '../manager/club_members_screen.dart';
import 'club_detail_screen.dart';
import 'club_list_screen.dart';
import 'event_calendar_screen.dart';
import 'event_detail_screen.dart';
import 'event_list_screen.dart';
import 'my_clubs_screen.dart';
import 'student_home_screen.dart';
import 'student_profile_screen.dart';

enum _StudentTab {
  home('Ana Sayfa', Icons.home_outlined, Icons.home_rounded),
  clubs('Topluluklar', Icons.groups_outlined, Icons.groups_rounded),
  events(
    'Etkinlikler',
    Icons.local_activity_outlined,
    Icons.local_activity_rounded,
  ),
  calendar('Takvim', Icons.calendar_month_outlined, Icons.calendar_month),
  profile('Profil', Icons.person_outline, Icons.person);

  const _StudentTab(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class StudentShell extends StatefulWidget {
  const StudentShell({
    required this.data,
    this.clock = DateTime.now,
    this.photoUrl,
    this.onEditProfile,
    this.onOpenSettings,
    this.onSignOut,
    this.clubService,
    this.membershipService,
    this.clubsLoading = false,
    this.clubsError,
    this.onRetryClubs,
    super.key,
  });

  final StudentData data;

  // Şu anki zamanı veren fonksiyon. Testlerde sabit bir saat verilebilir.
  final DateTime Function() clock;
  final String? photoUrl;
  final VoidCallback? onEditProfile;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onSignOut;
  final ClubService? clubService;
  final MembershipService? membershipService;
  final bool clubsLoading;
  final Object? clubsError;
  final VoidCallback? onRetryClubs;

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  // Favoriler bu State'e aittir: kullanıcı değişince State de yenilenir.
  final _favorites = Favorites();
  // Açık olan detay sayfaları; aynı sayfa üst üste açılmaz.
  final _openPages = <String>{};
  _StudentTab _tab = _StudentTab.home;
  String? _categoryShortcut;
  String _queryShortcut = '';
  int _shortcutRevision = 0;

  // Saat bir kez okunup saklanmaz; aralıklarla yenilenir. Değer değişince
  // onu dinleyen ekranlar kendini yeniden çizer.
  late final _now = ValueNotifier<DateTime>(widget.clock());
  late final Timer _timer;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _refreshTime());
    // Uygulama arka plandan dönünce saati hemen güncelle.
    _lifecycle = AppLifecycleListener(onResume: _refreshTime);
  }

  void _refreshTime() => _now.value = widget.clock();

  @override
  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    _now.dispose();
    _favorites.dispose();
    super.dispose();
  }

  void _selectTab(_StudentTab tab) {
    FocusManager.instance.primaryFocus?.unfocus();
    _refreshTime();
    setState(() => _tab = tab);
  }

  void _browseEvents({String? category, String query = ''}) {
    _refreshTime();
    setState(() {
      _tab = _StudentTab.events;
      _categoryShortcut = category;
      _queryShortcut = query;
      _shortcutRevision++;
    });
  }

  // Hızlı çift dokunmada ikinci kopyanın açılmasını engeller.
  Future<void> _push(String key, WidgetBuilder builder) async {
    if (!_openPages.add(key)) return;
    await Navigator.of(context).push<void>(MaterialPageRoute(builder: builder));
    _openPages.remove(key);
  }

  void _openEvent(CampusEvent event) {
    _refreshTime();
    _push(
      'event:${event.id}',
      (_) => EventDetailScreen(
        event: event,
        clubName: widget.data.clubName(event.clubId),
        favorites: _favorites,
        now: _now,
        participantName: widget.data.profile.displayName,
      ),
    );
  }

  void _openClub(Club club) {
    _push(
      'club:${club.id}',
      (_) => ValueListenableBuilder<DateTime>(
        valueListenable: _now,
        builder: (context, now, _) => ClubDetailScreen(
          club: club,
          events: widget.data.events.where(
            (event) =>
                event.clubId == club.id &&
                event.status == EventStatus.published,
          ),
          now: now,
          favorites: _favorites,
          onEvent: _openEvent,
          clubService: widget.clubService,
          membershipService: widget.membershipService,
          profile: widget.data.profile,
          onManage: _manageClub,
        ),
      ),
    );
  }

  void _manageClub(Club club) {
    final clubs = widget.clubService;
    final memberships = widget.membershipService;
    if (clubs == null || memberships == null) return;
    _push(
      'manage:${club.id}',
      (_) =>
          ClubMembersScreen(club: club, clubs: clubs, memberships: memberships),
    );
  }

  void _openCollection(StudentCollection collection) {
    final clubs = widget.clubService;
    final memberships = widget.membershipService;
    if (collection == StudentCollection.clubs &&
        clubs != null &&
        memberships != null) {
      _push(
        'collection:${collection.name}',
        (_) => MyClubsScreen(
          userId: widget.data.profile.uid,
          clubs: clubs,
          memberships: memberships,
          onClub: _openClub,
        ),
      );
      return;
    }
    _push(
      'collection:${collection.name}',
      (_) => ValueListenableBuilder<DateTime>(
        valueListenable: _now,
        builder: (context, now, _) => ProfileCollectionScreen(
          collection: collection,
          data: widget.data,
          now: now,
          favorites: _favorites,
          onEvent: _openEvent,
          onClub: _openClub,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final width = MediaQuery.sizeOf(context).width;

    final wide = width >= AppTheme.wideBreakpoint;

    final pages = ValueListenableBuilder<DateTime>(
      valueListenable: _now,
      // IndexedStack sekmelerin arama ve kaydırma durumunu korur.
      builder: (context, now, _) => IndexedStack(
        index: _tab.index,
        children: [
          StudentHomeScreen(
            data: data,
            now: now,
            favorites: _favorites,
            photoUrl: widget.photoUrl,
            clubsLoading: widget.clubsLoading,
            clubsError: widget.clubsError,
            onRetryClubs: widget.onRetryClubs,
            onEvent: _openEvent,
            onClub: _openClub,
            onBrowseEvents: _browseEvents,
            onBrowseClubs: () => _selectTab(_StudentTab.clubs),
            onOpenProfile: () => _selectTab(_StudentTab.profile),
          ),
          ClubListScreen(
            clubs: data.clubs,
            onClub: _openClub,
            loading: widget.clubsLoading,
            error: widget.clubsError,
            onRetry: widget.onRetryClubs,
          ),
          EventListScreen(
            data: data,
            now: now,
            favorites: _favorites,
            onEvent: _openEvent,
            categoryShortcut: _categoryShortcut,
            queryShortcut: _queryShortcut,
            shortcutRevision: _shortcutRevision,
          ),
          EventCalendarScreen(
            data: data,
            now: now,
            favorites: _favorites,
            onEvent: _openEvent,
          ),
          StudentProfileScreen(
            data: data,
            photoUrl: widget.photoUrl,
            onCollection: _openCollection,
            onEditProfile: widget.onEditProfile,
            onOpenSettings: widget.onOpenSettings,
            onSignOut: widget.onSignOut,
          ),
        ],
      ),
    );

    // Geri tuşu önce ana sekmeye döner, ana sekmede uygulamadan çıkar.
    return PopScope(
      canPop: _tab == _StudentTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _selectTab(_StudentTab.home);
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppTheme.white,
          titleSpacing: 16,
          title: const _BrandHeader(),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(color: AppTheme.border, height: 1),
          ),
        ),
        // Geniş ekranda menü solda, mobilde altta.
        body: wide
            ? Row(
                children: [
                  NavigationRail(
                    labelType: NavigationRailLabelType.all,
                    selectedIndex: _tab.index,
                    onDestinationSelected: (index) =>
                        _selectTab(_StudentTab.values[index]),
                    destinations: [
                      for (final tab in _StudentTab.values)
                        NavigationRailDestination(
                          icon: Icon(tab.icon),
                          selectedIcon: Icon(tab.selectedIcon),
                          label: Text(tab.label),
                        ),
                    ],
                  ),
                  const VerticalDivider(width: 1, color: AppTheme.border),
                  Expanded(child: pages),
                ],
              )
            : pages,
        bottomNavigationBar: wide
            ? null
            : DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppTheme.white,
                  border: Border(top: BorderSide(color: AppTheme.border)),
                ),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: NavigationBar(
                      labelBehavior: width < 360
                          ? NavigationDestinationLabelBehavior.onlyShowSelected
                          : NavigationDestinationLabelBehavior.alwaysShow,
                      selectedIndex: _tab.index,
                      onDestinationSelected: (index) =>
                          _selectTab(_StudentTab.values[index]),
                      destinations: [
                        for (final tab in _StudentTab.values)
                          NavigationDestination(
                            icon: Icon(tab.icon),
                            selectedIcon: Icon(tab.selectedIcon),
                            label: tab.label,
                            tooltip: '',
                          ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const BrandMark(size: 36),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            'CampusFlow',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
