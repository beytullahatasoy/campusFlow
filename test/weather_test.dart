import 'package:campus_flow/main.dart';
import 'package:campus_flow/models/campus_event.dart';
import 'package:campus_flow/models/favorites.dart';
import 'package:campus_flow/screens/student/event_detail_screen.dart';
import 'package:campus_flow/services/weather_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'sample_student_data.dart';

const _body =
    '{"daily":{"time":["2027-01-04"],"weather_code":[61],'
    '"temperature_2m_max":[9.2],"temperature_2m_min":[5.2],'
    '"precipitation_probability_max":[23]}}';

void main() {
  test('requests the day and reads the JSON response', () async {
    late Uri requested;
    final service = WeatherService(
      client: MockClient((request) async {
        requested = request.url;
        return http.Response(_body, 200);
      }),
    );
    final weather = await service.fetch(DateTime(2027, 1, 4));

    expect(requested.host, 'api.open-meteo.com');
    expect(requested.queryParameters['start_date'], '2027-01-04');
    expect(requested.queryParameters['end_date'], '2027-01-04');
    expect(
      weather.summary,
      'Yağmurlu · en düşük 5°, en yüksek 9° · yağış ihtimali %23',
    );
  });

  test('throws when the server returns an error', () {
    final service = WeatherService(
      client: MockClient((_) async => http.Response('{"error":true}', 400)),
    );
    expect(service.fetch(DateTime(2027, 1, 4)), throwsException);
  });

  testWidgets('detail shows the forecast only when it is available', (
    tester,
  ) async {
    final now = DateTime.utc(2027, 3, 11, 12);
    final event = sampleStudentData(now).events
        .firstWhere((event) => event.id == 'fotograf-yuruyusu');
    var requests = 0;

    Future<void> open(CampusEvent event, int statusCode) async {
      await tester.pumpWidget(
        CampusFlowApp(
          key: UniqueKey(),
          home: EventDetailScreen(
            event: event,
            clubName: 'Fotoğrafçılık',
            favorites: Favorites(),
            now: ValueNotifier(now),
            weatherService: WeatherService(
              client: MockClient((_) async {
                requests++;
                return http.Response(_body, statusCode);
              }),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await open(event, 200);
    expect(find.textContaining('Yağmurlu'), findsOneWidget);

    // Servis hata verirse satır gizlenir, etkinlik bilgileri kalır.
    await open(event, 500);
    expect(find.textContaining('hava tahmini'), findsNothing);
    expect(find.text('Açık havada'), findsOneWidget);
    expect(requests, 2);

    // Kapalı alandaki, uzak tarihteki ve tamamlanan etkinlikte istek atılmaz.
    CampusEvent change(Map<String, Object?> fields) =>
        CampusEvent.fromMap(event.id, {...event.toMap(), ...fields});
    await open(change({'outdoor': false}), 200);
    await open(
      change({
        'startsAt': now.add(const Duration(days: 40)),
        'endsAt': now.add(const Duration(days: 40, hours: 2)),
      }),
      200,
    );
    await open(change({'status': 'completed'}), 200);
    expect(requests, 2);
  });
}
