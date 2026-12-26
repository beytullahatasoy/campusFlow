import 'package:campus_flow/main.dart';
import 'package:campus_flow/screens/student/student_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sample_student_data.dart';

final _now = DateTime.utc(2027, 3, 11, 12);

Widget _app() => CampusFlowApp(
  home: StudentShell(data: sampleStudentData(_now), clock: () => _now),
);

Future<void> _openTab(WidgetTester tester, int index) async {
  await tester.tap(find.byType(NavigationDestination).at(index));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'filters events and keeps selection after returning from detail',
    (tester) async {
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();

      expect(find.text('CampusFlow'), findsOneWidget);
      expect(find.text('Kampüsü keşfet'), findsOneWidget);
      await _openTab(tester, 2);
      expect(find.text('Flutter ile İlk Uygulaman'), findsOneWidget);
      expect(find.text('Kampüs Fotoğraf Yürüyüşü'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Kültür ve sanat'));
      await tester.pumpAndSettle();
      expect(find.text('Flutter ile İlk Uygulaman'), findsNothing);
      expect(find.text('Bahar Voleybol Buluşması'), findsNothing);

      final event = find.text('Kampüs Fotoğraf Yürüyüşü');
      await tester.ensureVisible(event);
      await tester.tap(event);
      await tester.pumpAndSettle();
      expect(find.text('Etkinlik detayı'), findsOneWidget);
      expect(find.text('Fotoğrafçılık Topluluğu'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Kampüs Fotoğraf Yürüyüşü'), findsOneWidget);
      expect(find.text('Flutter ile İlk Uygulaman'), findsNothing);
      await _openTab(tester, 1);
      await _openTab(tester, 2);
      expect(find.text('Flutter ile İlk Uygulaman'), findsNothing);
    },
  );

  testWidgets('rejects a blank form and returns after local validation', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final event = find.text('Flutter ile İlk Uygulaman');
    await tester.ensureVisible(event);
    await tester.tap(event);
    await tester.pumpAndSettle();
    final openForm = find.text('Örnek katılım formu');
    await tester.ensureVisible(openForm);
    await tester.tap(openForm);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), '   ');
    await tester.tap(find.text('Formu doğrula'));
    await tester.pumpAndSettle();
    expect(find.text('Ad soyad alanını doldur.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Deniz Kaya');
    await tester.tap(find.text('Formu doğrula'));
    await tester.pumpAndSettle();
    expect(find.text('Etkinlik detayı'), findsOneWidget);
    expect(
      find.text('Örnek form doğrulandı. Bilgiler gönderilmedi.'),
      findsOneWidget,
    );
  });

  testWidgets('lays out the event list on a narrow screen with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await _openTab(tester, 2);
    await tester.ensureVisible(find.text('Bahar Voleybol Buluşması'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Bahar Voleybol Buluşması').hitTestable(), findsOneWidget);
    await _openTab(tester, 3);
    expect(tester.takeException(), isNull);
    await _openTab(tester, 4);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens a club from search and lists only its published events', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await _openTab(tester, 1);

    await tester.enterText(find.byType(TextField), 'eşleşme yok');
    await tester.pumpAndSettle();
    expect(find.text('Aramana uygun topluluk bulunamadı.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'FOTOĞRAFÇILIK');
    await tester.pumpAndSettle();
    final club = find.text('Fotoğrafçılık Topluluğu');
    await tester.ensureVisible(club);
    await tester.tap(club);
    await tester.pumpAndSettle();
    expect(find.text('Topluluk detayı'), findsOneWidget);
    expect(find.text('Kampüs Fotoğraf Yürüyüşü'), findsOneWidget);
    expect(find.text('Kampüsten Kareler Sergisi'), findsNothing);
    expect(find.text('Bahar Voleybol Buluşması'), findsNothing);
  });

  testWidgets('shows and removes a local favorite from the profile', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    final card = find.text('Flutter ile İlk Uygulaman');
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Favorilere ekle'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Favorilerden çıkar'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await _openTab(tester, 4);
    final favorites = find.text('Favorilerim');
    await tester.ensureVisible(favorites);
    await tester.tap(favorites);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Favorilerden çıkar'));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Bir etkinliğin detayından favorilerine'),
      findsOneWidget,
    );
  });

  testWidgets('filters calendar days and keeps the selected view across tabs', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await _openTab(tester, 3);
    expect(find.text('Flutter ile İlk Uygulaman'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Hafta'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Katılımlarım'));
    await tester.pumpAndSettle();
    expect(find.text('Flutter ile İlk Uygulaman'), findsOneWidget);
    await tester.tap(find.text('Bugün'));
    await tester.pumpAndSettle();
    expect(find.text('Bu gün için katılımın yok.'), findsOneWidget);

    await _openTab(tester, 0);
    await _openTab(tester, 3);
    expect(
      find.widgetWithText(ChoiceChip, 'Hafta').evaluate().single.widget,
      isA<ChoiceChip>().having((chip) => chip.selected, 'selected', isTrue),
    );
    expect(find.text('Bu gün için katılımın yok.'), findsOneWidget);
  });

  testWidgets('opens an event category from home and shows archive status', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    final category = find.widgetWithText(ActionChip, 'Spor');
    await tester.ensureVisible(category);
    await tester.tap(category);
    await tester.pumpAndSettle();
    expect(find.text('Bahar Voleybol Buluşması'), findsOneWidget);
    expect(find.text('Flutter ile İlk Uygulaman'), findsNothing);

    await tester.tap(find.widgetWithText(FilterChip, 'Geçmiş ve iptal'));
    await tester.pumpAndSettle();
    final cancelled = find.text('Açık Hava Antrenmanı');
    await tester.ensureVisible(cancelled);
    await tester.tap(cancelled);
    await tester.pumpAndSettle();
    expect(find.text('İptal edildi'), findsOneWidget);
    expect(find.text('Örnek katılım formu'), findsNothing);
  });
}
