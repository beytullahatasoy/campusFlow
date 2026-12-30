import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather.dart';

// Hava tahminini Open-Meteo REST API'sinden alır. Anahtar gerektirmez.
class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  // API yaklaşık iki haftalık tahmin verir.
  static const maxDaysAhead = 14;

  final http.Client _client;

  Future<Weather> fetch(DateTime day) async {
    final date =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-'
        '${day.day.toString().padLeft(2, '0')}';
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      // Kütahya
      'latitude': '39.42',
      'longitude': '29.98',
      'daily':
          'weather_code,temperature_2m_max,temperature_2m_min,'
          'precipitation_probability_max',
      'timezone': 'Europe/Istanbul',
      'start_date': date,
      'end_date': date,
    });

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('Hava tahmini alınamadı: ${response.statusCode}');
    }
    return Weather.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}
