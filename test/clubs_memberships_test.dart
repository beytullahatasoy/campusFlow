import 'package:campus_flow/main.dart';
import 'package:campus_flow/models/club.dart';
import 'package:campus_flow/models/membership.dart';
import 'package:campus_flow/screens/auth/auth_gate.dart';
import 'package:campus_flow/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

const _clubName = 'Canlı Yazılım Topluluğu';

Future<void> _start(
  WidgetTester tester,
  FakeMembershipService memberships, {
  bool managesClub = false,
}) async {
  final club = Club(
    id: 'yazilim',
    name: _clubName,
    description: 'Kod atölyeleri',
    category: 'technology',
    contact: 'iletisim@example.org',
    adminUids: managesClub ? ['u1'] : [],
  );
  await tester.pumpWidget(
    CampusFlowApp(
      home: AuthGate(
        authService: FakeAuthService(
          const AuthUser(
            uid: 'u1',
            email: 'ayse@example.org',
            emailVerified: true,
          ),
        ),
        profileService: FakeProfileService(completeProfile()),
        clubService: FakeClubService([club]),
        membershipService: memberships,
        eventService: FakeEventService(),
        favoriteService: FakeFavoriteService(),
        taskService: FakeTaskService(),
        registrationService: FakeRegistrationService(),
        reportService: FakeReportService(),
        requestService: FakeClubRequestService(),
        followService: FakeFollowService(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await _tap(tester, find.byType(NavigationDestination).at(1));
  await _tap(tester, find.text(_clubName));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  test(
    'membership maps preserve the document identity fields and UTC date',
    () {
      final data = {
        'clubId': 'yazilim',
        'userId': 'u1',
        'displayName': 'Ayşe Yılmaz',
        'status': 'pending',
        'createdAt': DateTime.utc(2027),
      };
      final membership = Membership.fromMap(data);
      expect(
        Membership.documentId(membership.clubId, membership.userId),
        'yazilim_u1',
      );
      expect(membership.toMap(), data);
    },
  );

  testWidgets(
    'student applies, reapplies and sees approved clubs update live',
    (tester) async {
      final memberships = FakeMembershipService();
      await _start(tester, memberships);
      expect(find.text('Topluluğu yönet'), findsNothing);
      await _tap(tester, find.text('Başvur'));
      expect(find.text('Başvuru bekliyor'), findsOneWidget);
      expect(find.text('Başvur'), findsNothing);

      final record = (await memberships.watchForUser('u1').first).single;
      await memberships.changeStatus(record, MembershipStatus.rejected);
      await tester.pumpAndSettle();
      expect(find.text('Reddedildi'), findsOneWidget);
      await _tap(tester, find.text('Yeniden başvur'));
      expect(find.text('Başvuru bekliyor'), findsOneWidget);

      await _tap(tester, find.byType(BackButton));
      await _tap(tester, find.byType(NavigationDestination).at(4));
      await _tap(tester, find.text('Topluluklarım'));
      expect(find.text('Henüz onaylanmış üyeliğin yok.'), findsOneWidget);

      await memberships.changeStatus(record, MembershipStatus.approved);
      await tester.pumpAndSettle();
      expect(find.text(_clubName), findsOneWidget);
      await memberships.changeStatus(record, MembershipStatus.removed);
      await tester.pumpAndSettle();
      expect(find.text(_clubName), findsNothing);
      expect(find.text('Henüz onaylanmış üyeliğin yok.'), findsOneWidget);
    },
  );

  testWidgets(
    'manager moves applications between lists and edits club contact',
    (tester) async {
      final memberships = FakeMembershipService();
      await memberships.apply(
        clubId: 'yazilim',
        userId: 'aday',
        displayName: 'Öğrenci Aday',
      );
      await _start(tester, memberships, managesClub: true);
      await _tap(tester, find.text('Topluluğu yönet'));
      await _tap(tester, find.text('Üyeler'));
      expect(find.text('Bekleyen başvurular'), findsOneWidget);
      expect(find.text('Öğrenci Aday'), findsOneWidget);
      await _tap(tester, find.text('Onayla'));
      expect(find.text('Bekleyen başvuru yok.'), findsOneWidget);
      await _tap(tester, find.text('Üyeliği sonlandır'));
      expect(find.text('Henüz onaylı üye yok.'), findsOneWidget);

      await _tap(tester, find.text('Topluluk profilini düzenle'));
      await tester.enterText(
        find.widgetWithText(TextFormField, 'İletişim bilgisi'),
        'yeni@example.org',
      );
      await _tap(tester, find.text('Kaydet'));
      await _tap(tester, find.byType(BackButton));
      await _tap(tester, find.byType(BackButton));
      expect(find.text('yeni@example.org'), findsOneWidget);
    },
  );
}
