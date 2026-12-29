import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/student_data.dart';
import '../../models/app_notification.dart';
import '../../models/campus_event.dart';
import '../../models/club.dart';
import '../../models/favorites.dart';
import '../../services/campus_services.dart';
import '../../services/notification_center.dart';
import '../admin/admin_panel_screen.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/sign_in_prompt.dart';
import '../../widgets/student_page.dart';
import '../manager/manage_event_screen.dart';
import '../manager/manager_panel_screen.dart';
import 'club_detail_screen.dart';
import 'club_list_screen.dart';
import 'club_request_screen.dart';
import 'event_calendar_screen.dart';
import 'event_detail_screen.dart';
import 'event_list_screen.dart';
import 'my_clubs_screen.dart';
import 'my_registrations_screen.dart';
import 'my_tasks_screen.dart';
import 'notifications_screen.dart';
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
    this.services,
    this.clubsLoading = false,
    this.clubsError,
    this.onRetryClubs,
    this.eventsLoading = false,
    this.eventsError,
    this.onRetryEvents,
    this.openClubRequest = false,
    this.onClubRequestOpened,
    this.onSignIn,
    this.initialEvent,
    this.initialClub,
    this.onInitialOpened,
    super.key,
  });

  final StudentData data;

  // Şu anki zamanı veren fonksiyon. Testlerde sabit bir saat verilebilir.
  final DateTime Function() clock;
  final String? photoUrl;
  final VoidCallback? onEditProfile;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onSignOut;
  // null ise (testlerdeki önizleme) veriler yalnızca bellekte tutulur.
  final CampusServices? services;
  final bool clubsLoading;
  final Object? clubsError;
  final VoidCallback? onRetryClubs;
  final bool eventsLoading;
  final Object? eventsError;
  final VoidCallback? onRetryEvents;
  // Kayıtta "başkanıyım" denildiyse başvuru formu bir kez açılır.
  final bool openClubRequest;
  final VoidCallback? onClubRequestOpened;
  // Verilirse misafir modudur. event/club: girişten sonra dönülecek sayfa.
  final void Function({required bool register, CampusEvent? event, Club? club})?
  onSignIn;
  // Giriş öncesinde bakılan sayfa; bir kez yeniden açılır.
  final CampusEvent? initialEvent;
  final Club? initialClub;
  final VoidCallback? onInitialOpened;

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  // Favoriler bu State'e aittir: kullanıcı değişince State de yenilenir.
  late final _favorites = Favorites(
    service: _guest ? null : widget.services?.favorites,
    uid: widget.data.profile.uid,
    requireSignIn: _guest ? _promptSignIn : null,
  );
  bool get _guest => widget.onSignIn != null;
  // Üstte açılan sayfalar da canlı veriyi görsün diye veri bir notifier'da.
  late final _data = ValueNotifier(widget.data);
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
  NotificationCenter? _notifications;
  StreamSubscription<bool>? _adminSubscription;
  bool _isAdmin = false;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _refreshTime());
    // Uygulama arka plandan dönünce saati hemen güncelle.
    _lifecycle = AppLifecycleListener(onResume: _refreshTime);

    if (widget.initialEvent != null || widget.initialClub != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onInitialOpened?.call();
        if (widget.initialEvent case final event?) {
          _openEvent(event);
        } else if (widget.initialClub case final club?) {
          _openClub(club);
        }
      });
    }

    final services = widget.services;
    // Misafirin kişisel verisi yoktur.
    if (services == null || _guest) return;
    _notifications = NotificationCenter(services: services, data: widget.data);
    // Menüyü göstermek için; asıl yetki güvenlik kurallarında denetlenir.
    _adminSubscription = services.requests
        .watchIsAdmin(widget.data.profile.uid)
        .listen(
          (isAdmin) => setState(() => _isAdmin = isAdmin),
          onError: (Object error) => debugPrint('Yetki okunamadı: $error'),
        );
    if (widget.openClubRequest) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onClubRequestOpened?.call();
        _openClubRequest();
      });
    }
  }

  Future<void> _promptSignIn({CampusEvent? event, Club? club}) async {
    final register = await showSignInPrompt(context);
    if (register == null || !mounted) return;
    widget.onSignIn?.call(register: register, event: event, club: club);
  }

  void _openClubRequest() {
    final services = widget.services;
    if (services == null) return;
    _push(
      'request',
      (_) => ValueListenableBuilder<StudentData>(
        valueListenable: _data,
        builder: (context, data, _) => ClubRequestScreen(
          profile: data.profile,
          clubs: data.clubs,
          service: services.requests,
        ),
      ),
    );
  }

  void _openNotifications() {
    final center = _notifications;
    if (center == null) return;
    _push(
      'notifications',
      (_) => NotificationsScreen(
        center: center,
        now: _now,
        onOpen: (item) {
          final event = item.event;
          if (event != null) return _openEvent(event);
          switch (item.kind) {
            case NotificationKind.task:
              _openCollection(StudentCollection.tasks);
            case NotificationKind.request:
              _openClubRequest();
            case NotificationKind.membership:
              _openCollection(StudentCollection.clubs);
            case NotificationKind.event:
              break;
          }
        },
      ),
    );
  }

  void _refreshTime() => _now.value = widget.clock();

  @override
  void didUpdateWidget(covariant StudentShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Çizim sırasında başka sayfayı yeniden çizdirmemek için çerçeve sonrası.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _data.value = widget.data;
      _notifications?.update(widget.data);
    });
  }

  @override
  void dispose() {
    _adminSubscription?.cancel();
    _notifications?.dispose();
    _data.dispose();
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
      (_) => ValueListenableBuilder<StudentData>(
        valueListenable: _data,
        builder: (context, data, _) => EventDetailScreen(
          event: event,
          clubName: data.clubName(event.clubId),
          favorites: _favorites,
          now: _now,
          profile: _guest ? null : data.profile,
          registrationService: _guest ? null : widget.services?.registrations,
          eventService: widget.services?.events,
          onSignIn: _guest ? () => _promptSignIn(event: event) : null,
        ),
      ),
    );
  }

  // Yönetici kendi planını (taslak da olabilir) yönetim ekranında açar.
  void _openPlan(CampusEvent event) {
    final services = widget.services;
    if (services == null) return;
    _push(
      'plan:${event.id}',
      (_) => ManageEventScreen(eventId: event.id, services: services),
    );
  }

  void _openClub(Club club) {
    _push(
      'club:${club.id}',
      (_) => ListenableBuilder(
        listenable: Listenable.merge([_now, _data]),
        builder: (context, _) => ClubDetailScreen(
          club: club,
          events: _data.value.events.where(
            (event) =>
                event.clubId == club.id &&
                event.status == EventStatus.published,
          ),
          now: _now.value,
          favorites: _favorites,
          onEvent: _openEvent,
          clubService: widget.services?.clubs,
          membershipService: _guest ? null : widget.services?.memberships,
          profile: _guest ? null : _data.value.profile,
          followService: _guest ? null : widget.services?.follows,
          onSignIn: _guest ? () => _promptSignIn(club: club) : null,
          onManage: _manageClub,
        ),
      ),
    );
  }

  void _manageClub(Club club) {
    final services = widget.services;
    if (services == null) return;
    _push(
      'manage:${club.id}',
      (_) => ManagerPanelScreen(club: club, services: services),
    );
  }

  void _openCollection(StudentCollection collection) {
    final services = widget.services;
    if (collection == StudentCollection.registrations && services != null) {
      _push(
        'collection:${collection.name}',
        (_) => ValueListenableBuilder<StudentData>(
          valueListenable: _data,
          builder: (context, data, _) => MyRegistrationsScreen(
            data: data,
            service: services.registrations,
            onEvent: _openEvent,
          ),
        ),
      );
      return;
    }
    if (collection == StudentCollection.tasks && services != null) {
      _push(
        'collection:${collection.name}',
        (_) => ValueListenableBuilder<StudentData>(
          valueListenable: _data,
          builder: (context, data, _) =>
              MyTasksScreen(data: data, services: services),
        ),
      );
      return;
    }
    if (collection == StudentCollection.clubs && services != null) {
      _push(
        'collection:${collection.name}',
        (_) => MyClubsScreen(
          userId: widget.data.profile.uid,
          clubs: services.clubs,
          memberships: services.memberships,
          onClub: _openClub,
        ),
      );
      return;
    }
    _push(
      'collection:${collection.name}',
      (_) => ListenableBuilder(
        listenable: Listenable.merge([_now, _data]),
        builder: (context, _) => ProfileCollectionScreen(
          collection: collection,
          data: _data.value,
          now: _now.value,
          favorites: _favorites,
          onEvent: _openEvent,
          onClub: _openClub,
        ),
      ),
    );
  }

  // Misafirde son sekme Profil yerine Giriş olur.
  String _label(_StudentTab tab) =>
      _guest && tab == _StudentTab.profile ? 'Giriş' : tab.label;

  IconData _icon(_StudentTab tab, bool selected) {
    if (_guest && tab == _StudentTab.profile) return Icons.login;
    return selected ? tab.selectedIcon : tab.icon;
  }

  Widget _guestPage() => StudentPage(
    maxWidth: 500,
    title: 'Hesabın',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const EmptyState(
          message:
              'Etkinliklere kayıt olmak, toplulukları takip etmek ve '
              'bildirim almak için giriş yap.',
          icon: Icons.person_outline,
        ),
        const SizedBox(height: 16),
        AppButton(
          label: 'Giriş yap',
          onPressed: () => widget.onSignIn?.call(register: false),
        ),
        const SizedBox(height: 8),
        AppButton(
          label: 'Kayıt ol',
          outlined: true,
          onPressed: () => widget.onSignIn?.call(register: true),
        ),
      ],
    ),
  );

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
            eventsLoading: widget.eventsLoading,
            eventsError: widget.eventsError,
            onRetryEvents: widget.onRetryEvents,
            onBrowseEvents: _browseEvents,
            onBrowseClubs: () => _selectTab(_StudentTab.clubs),
            onOpenProfile: _guest
                ? null
                : () => _selectTab(_StudentTab.profile),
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
            loading: widget.eventsLoading,
            error: widget.eventsError,
            onRetry: widget.onRetryEvents,
            now: now,
            favorites: _favorites,
            onEvent: _openEvent,
            categoryShortcut: _categoryShortcut,
            queryShortcut: _queryShortcut,
            shortcutRevision: _shortcutRevision,
          ),
          EventCalendarScreen(
            data: data,
            watchPlans: widget.services?.events.watchForClubs,
            onPlan: _openPlan,
            now: now,
            favorites: _favorites,
            onEvent: _openEvent,
          ),
          if (_guest)
            _guestPage()
          else
            StudentProfileScreen(
              data: data,
              onManageClub: widget.services == null ? null : _manageClub,
              onClubRequest: widget.services == null ? null : _openClubRequest,
              onAdmin: _isAdmin
                  ? () => _push(
                      'admin',
                      (_) =>
                          AdminPanelScreen(service: widget.services!.requests),
                    )
                  : null,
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
          actions: [
            // Dar ekranda veya büyük yazıda metin sığmaz; simge gösterilir.
            if (_guest &&
                MediaQuery.textScalerOf(context).scale(14) * 16 >
                    MediaQuery.sizeOf(context).width)
              IconButton(
                tooltip: 'Giriş yap',
                onPressed: () => widget.onSignIn!(register: false),
                icon: const Icon(Icons.login),
              )
            else if (_guest)
              TextButton(
                onPressed: () => widget.onSignIn!(register: false),
                child: const Text('Giriş yap'),
              ),
            if (_notifications case final center?)
              ListenableBuilder(
                listenable: Listenable.merge([center, _now]),
                builder: (context, _) {
                  final unread = center.unreadCount(_now.value);
                  return IconButton(
                    tooltip: 'Bildirimler',
                    onPressed: _openNotifications,
                    icon: Badge(
                      isLabelVisible: unread > 0,
                      label: Text('$unread'),
                      child: const Icon(Icons.notifications_none),
                    ),
                  );
                },
              ),
            const SizedBox(width: 8),
          ],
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
                          icon: Icon(_icon(tab, false)),
                          selectedIcon: Icon(_icon(tab, true)),
                          label: Text(_label(tab)),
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
                            icon: Icon(_icon(tab, false)),
                            selectedIcon: Icon(_icon(tab, true)),
                            label: _label(tab),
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
