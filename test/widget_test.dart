import 'package:campus_flow/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'filters events and keeps selection after returning from detail',
    (tester) async {
      await tester.pumpWidget(const CampusFlowApp());
      await tester.pumpAndSettle();

      expect(find.text('CampusFlow'), findsOneWidget);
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
    },
  );

  testWidgets('rejects a blank form and returns after local validation', (
    tester,
  ) async {
    await tester.pumpWidget(const CampusFlowApp());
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

    await tester.pumpWidget(const CampusFlowApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Bahar Voleybol Buluşması'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Bahar Voleybol Buluşması').hitTestable(), findsOneWidget);
  });
}
