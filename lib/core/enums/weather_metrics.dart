enum WeatherMetric {
  temperature('Sıcaklık', '°C'),
  humidity('Nem', '%'),
  mq135('Hava Gaz Kalitesi', 'ppm'),
  lightFlux('Işık Akısı', 'lux');

  const WeatherMetric(this.displayName, this.unit);
  
  final String displayName;
  final String unit;
  
  static WeatherMetric fromString(String value) {
    return WeatherMetric.values.firstWhere(
      (metric) => metric.displayName == value,
      orElse: () => WeatherMetric.temperature,
    );
  }
}

enum WeatherCondition {
  sunny(1, 'Güneşli', '☀️'),
  cloudy(2, 'Bulutlu', '☁️'),
  rainy(3, 'Yağmurlu', '🌧️'),
  stormy(4, 'Fırtınalı', '⛈️');

  const WeatherCondition(this.value, this.displayName, this.emoji);
  
  final int value;
  final String displayName;
  final String emoji;
  
  static WeatherCondition fromValue(int value) {
    return WeatherCondition.values.firstWhere(
      (condition) => condition.value == value,
      orElse: () => WeatherCondition.sunny,
    );
  }
}

enum AppTheme {
  light('Açık'),
  dark('Koyu'),
  system('Sistem');

  const AppTheme(this.displayName);
  
  final String displayName;
}

enum AppLanguage {
  turkish('Türkçe', 'tr'),
  english('English', 'en');

  const AppLanguage(this.displayName, this.code);
  
  final String displayName;
  final String code;
}
