class HourlyWeather {
  final String time;
  final int temperature;
  final int humidity;
  final double mq135;
  final double lightFlux;

  HourlyWeather({
    required this.time,
    required this.temperature,
    required this.humidity,
    required this.mq135,
    required this.lightFlux,
  });

  factory HourlyWeather.fromJson(Map<String, dynamic> json) {
    return HourlyWeather(
      time: json['time'] ?? '',
      temperature: json['temperature'] ?? 0,
      humidity: json['humidity'] ?? 0,
      mq135: (json['mq135'] ?? 0.0).toDouble(),
      lightFlux: (json['lightFlux'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'time': time,
      'temperature': temperature,
      'humidity': humidity,
      'mq135': mq135,
      'lightFlux': lightFlux,
    };
  }
}
