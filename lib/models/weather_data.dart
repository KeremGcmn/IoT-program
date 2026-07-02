class WeatherData {
  final String city;
  final int temperature;
  final String condition;
  final String icon;
  final int humidity;
  final double lightFlux;
  final double mq135;

  WeatherData({
    required this.city,
    required this.temperature,
    required this.condition,
    required this.icon,
    required this.humidity,
    required this.lightFlux,
    required this.mq135,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      city: json['city'] ?? '',
      temperature: json['temperature'] ?? 0,
      condition: json['condition'] ?? '',
      icon: json['icon'] ?? '',
      humidity: json['humidity'] ?? 0,
      lightFlux: (json['lightFlux'] ?? 0.0).toDouble(),
      mq135: (json['mq135'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'city': city,
      'temperature': temperature,
      'condition': condition,
      'icon': icon,
      'humidity': humidity,
      'lightFlux': lightFlux,
      'mq135': mq135,
    };
  }
}
