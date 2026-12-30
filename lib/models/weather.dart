// Bir günün hava tahmini. Open-Meteo'nun JSON yanıtından oluşturulur.
class Weather {
  const Weather({
    required this.code,
    required this.minTemperature,
    required this.maxTemperature,
    this.rainChance,
  });

  // API her alanı gün listesi olarak döndürür; tek gün istendiği için ilk
  // eleman okunur.
  factory Weather.fromJson(Map<String, dynamic> json) {
    final daily = json['daily'] as Map<String, dynamic>;
    num? first(String field) => (daily[field] as List).first as num?;

    return Weather(
      code: first('weather_code')!.toInt(),
      minTemperature: first('temperature_2m_min')!.round(),
      maxTemperature: first('temperature_2m_max')!.round(),
      rainChance: first('precipitation_probability_max')?.round(),
    );
  }

  final int code;
  final int minTemperature;
  final int maxTemperature;
  final int? rainChance;

  // Dünya Meteoroloji Örgütü'nün hava durumu kodları.
  String get label => switch (code) {
    0 => 'Açık',
    1 || 2 => 'Az bulutlu',
    3 => 'Bulutlu',
    45 || 48 => 'Sisli',
    >= 51 && <= 67 || >= 80 && <= 82 => 'Yağmurlu',
    >= 71 && <= 77 || 85 || 86 => 'Karlı',
    >= 95 => 'Fırtınalı',
    _ => 'Değişken',
  };

  String get summary =>
      '$label · en düşük $minTemperature°, en yüksek $maxTemperature°'
      '${rainChance == null ? '' : ' · yağış ihtimali %$rainChance'}';
}
