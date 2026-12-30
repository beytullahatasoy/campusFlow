import 'dart:convert';
import 'dart:io';

import 'package:campus_flow/main.dart';
import 'package:campus_flow/models/campus_event.dart';
import 'package:campus_flow/models/favorites.dart';
import 'package:campus_flow/screens/student/event_detail_screen.dart';
import 'package:campus_flow/widgets/event_artwork.dart';
import 'package:campus_flow/widgets/event_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sample_student_data.dart';

// 1x1 piksellik geçerli PNG.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9'
  'awAAAABJRU5ErkJggg==',
);

final _categoryPhoto = find.byWidgetPredicate(
  (widget) => widget is Image && widget.image is AssetImage,
);

void main() {
  final now = DateTime.utc(2027, 3, 11, 12);
  final sample = sampleStudentData(now).events
      .firstWhere((event) => event.id == 'fotograf-yuruyusu');
  final event = CampusEvent.fromMap(sample.id, {
    ...sample.toMap(),
    'imageUrl': 'https://example.org/afis.jpg',
  });

  Finder networkImage() => find.byWidgetPredicate(
    (widget) =>
        widget is Image &&
        widget.image is NetworkImage &&
        (widget.image as NetworkImage).url == event.imageUrl,
  );

  // Test ortamında bütün ağ istekleri 400 döner; varsayılan görsel kalmalı.
  testWidgets('cards request the event image and fall back on error', (
    tester,
  ) async {
    for (final compact in [true, false]) {
      await tester.pumpWidget(
        CampusFlowApp(
          key: ValueKey(compact),
          home: Scaffold(
            body: SingleChildScrollView(
              child: EventCard(
                event: event,
                clubName: 'Fotoğrafçılık',
                now: now,
                onTap: () {},
                favorites: Favorites(),
                compact: compact,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(networkImage(), findsOneWidget);
      expect(_categoryPhoto, findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('detail shows the image and the outdoor label', (tester) async {
    Future<void> open(CampusEvent event) async {
      await tester.pumpWidget(
        CampusFlowApp(
          key: ValueKey(event.outdoor),
          home: EventDetailScreen(
            event: event,
            clubName: 'Fotoğrafçılık',
            favorites: Favorites(),
            now: ValueNotifier(now),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await open(event);
    expect(networkImage(), findsOneWidget);
    expect(_categoryPhoto, findsOneWidget);
    expect(find.text('Açık havada'), findsOneWidget);
    await open(
      CampusEvent.fromMap(event.id, {...event.toMap(), 'outdoor': false}),
    );
    expect(find.text('Açık havada'), findsNothing);
  });

  testWidgets('a loaded image replaces the category photo', (tester) async {
    await tester.runAsync(() async {
      // Yalnız bu test, bilgisayardaki küçük bir sunucudan görsel okur.
      final overrides = HttpOverrides.current;
      HttpOverrides.global = null;
      final client = HttpClient();
      debugNetworkImageHttpClientProvider = () => client;
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) {
        request.response.headers.contentType = ContentType('image', 'png');
        request.response.add(_png);
        request.response.close();
      });
      try {
        final url = 'http://127.0.0.1:${server.port}/a.png';
        await tester.pumpWidget(
          CampusFlowApp(home: EventArtwork('arts', imageUrl: url)),
        );
        expect(_categoryPhoto, findsOneWidget);
        await precacheImage(
          NetworkImage(url),
          tester.element(find.byType(EventArtwork)),
        );
        await tester.pump();
        expect(_categoryPhoto, findsNothing);
      } finally {
        debugNetworkImageHttpClientProvider = null;
        HttpOverrides.global = overrides;
        client.close(force: true);
        await server.close(force: true);
      }
    });
  });
}
