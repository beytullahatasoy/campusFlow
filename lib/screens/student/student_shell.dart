import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/student_data.dart';
import '../../models/campus_event.dart';
import '../../models/club.dart';
import '../../theme/app_theme.dart';
import 'club_detail_screen.dart';
import 'club_list_screen.dart';
import 'event_calendar_screen.dart';
import 'event_detail_screen.dart';
import 'event_list_screen.dart';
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
    this.onEditProfile,
    this.onSignOut,
    super.key,
  });

  final StudentData data;

  // Şu anki zamanı veren fonksiyon. Testlerde sabit bir saat verilebilir.
  final DateTime Function() clock;
  final VoidCallback? onEditProfile;
  final VoidCallback? onSignOut;

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  final _favorites = ValueNotifier<Set<String>>(const {});
  _StudentTab _tab = _StudentTab.home;
  String? _categoryShortcut;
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

  void _browseEvents(String? category) {
    _refreshTime();
    setState(() {
      _tab = _StudentTab.events;
      _categoryShortcut = category;
      _shortcutRevision++;
    });
  }

  void _toggleFavorite(String id) {
    final ids = {..._favorites.value};
    if (!ids.remove(id)) ids.add(id);
    _favorites.value = Set.unmodifiable(ids);
  }

  void _openEvent(CampusEvent event) {
    _refreshTime();
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => EventDetailScreen(
          event: event,
          clubName: widget.data.clubName(event.clubId),
          favorites: _favorites,
          onToggleFavorite: () => _toggleFavorite(event.id),
          now: _now,
          participantName: widget.data.profile.displayName,
        ),
      ),
    );
  }

  void _openClub(Club club) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ValueListenableBuilder<DateTime>(
          valueListenable: _now,
          builder: (context, now, _) => ClubDetailScreen(
            club: club,
            events: widget.data.events.where(
              (event) =>
                  event.clubId == club.id &&
                  event.status == EventStatus.published,
            ),
            now: now,
            onEvent: _openEvent,
          ),
        ),
      ),
    );
  }

  void _openCollection(StudentCollection collection) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ValueListenableBuilder<DateTime>(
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.white,
        toolbarHeight: 66,
        titleSpacing: 0,
        title: const _BrandHeader(),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(color: AppTheme.border, height: 1),
        ),
      ),
      body: ValueListenableBuilder<DateTime>(
        valueListenable: _now,
        builder: (context, now, _) => IndexedStack(
          index: _tab.index,
          children: [
            StudentHomeScreen(
              data: data,
              now: now,
              onEvent: _openEvent,
              onClub: _openClub,
              onBrowseEvents: _browseEvents,
              onBrowseClubs: () => _selectTab(_StudentTab.clubs),
            ),
            ClubListScreen(clubs: data.clubs, onClub: _openClub),
            EventListScreen(
              data: data,
              now: now,
              onEvent: _openEvent,
              categoryShortcut: _categoryShortcut,
              shortcutRevision: _shortcutRevision,
            ),
            EventCalendarScreen(data: data, now: now, onEvent: _openEvent),
            StudentProfileScreen(
              data: data,
              onCollection: _openCollection,
              onEditProfile: widget.onEditProfile,
              onSignOut: widget.onSignOut,
            ),
          ],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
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
                  ),
              ],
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
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1160),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppTheme.navy,
                  borderRadius: BorderRadius.circular(AppTheme.controlRadius),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(
                    Icons.school_outlined,
                    color: AppTheme.gold,
                    size: 23,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  'CampusFlow',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
