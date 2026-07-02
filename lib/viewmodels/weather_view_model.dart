import 'package:flutter/foundation.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import '../core/constants/app_constants.dart';
import '../core/enums/weather_metrics.dart';
import 'dart:ui'; // Color sınıfı için

class WeatherViewModel extends ChangeNotifier {

  // Yeni state'ler: Cihaz ve Kullanıcı ID'leri
  String? _currentUserId;
  String? _currentDeviceId; // Seçilen cihazın ID'si

  // Constructor
  WeatherViewModel();

  // --- DÜZELTME: Bu getter NotificationsScreen tarafından kullanılıyor ---
  String? get selectedDeviceId => _currentDeviceId;

  final String _currentCity = AppConstants.defaultCity;
  final int _currentTemp = AppConstants.defaultTemperature;
  final String _currentCondition = AppConstants.defaultCondition;
  final WeatherMetric _selectedMetric = WeatherMetric.temperature;

  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  String get currentCity => _currentCity;
  int get currentTemp => _currentTemp;
  String get currentCondition => _currentCondition;
  WeatherMetric get selectedMetric => _selectedMetric;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage ?? '';

  // Mock veri
  final Map<String, List<int>> mockData = {
    'Sıcaklık': [24, 26, 25, 22, 21, 20, 19, 18],
    'Nem': [65, 70, 75, 78, 76, 70, 68, 65],
  };

  final List<String> hourlyLabels = ['09:00', '10:00', '11:00', '12:00', '13:00', '14:00', '15:00', '16:00'];

  // Cihaz Seçimi
  void setSelectedDevice(String userId, String deviceId) {
    if (_currentUserId == userId && _currentDeviceId == deviceId) {
      return;
    }
    _currentUserId = userId;
    _currentDeviceId = deviceId;
    fetchWeatherData();
    notifyListeners();
  }

  // Veri Çekme (Mock Graph için)
  Future<void> fetchWeatherData() async {
    if (_currentUserId == null || _currentDeviceId == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final snapshot = await FirebaseDatabase.instance
          .ref("metrics/$_currentUserId/$_currentDeviceId")
          .orderByChild('timestamp')
          .limitToLast(8)
          .get();

      List<int> newGraphData = [];
      List<String> newHourlyLabels = [];

      if (snapshot.exists && snapshot.value is Map) {
        final Map<dynamic, dynamic> values = snapshot.value as Map<dynamic, dynamic>;
        List<Map<dynamic, dynamic>> items = values.values
            .whereType<Map<dynamic, dynamic>>()
            .toList();

        items.sort((a, b) => (a['timestamp'] as int? ?? 0).compareTo(b['timestamp'] as int? ?? 0));

        for (var item in items) {
          final temp = item['temperature'];
          final timestamp = item['timestamp'];

          if (temp != null && timestamp != null) {
            if (temp is double) {
              newGraphData.add(temp.round());
            } else if (temp is int) {
              newGraphData.add(temp);
            }
            final dt = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000).toLocal();
            newHourlyLabels.add(DateFormat('HH:mm').format(dt));
          }
        }
      }
      mockData['Sıcaklık'] = newGraphData;
      hourlyLabels.clear();
      hourlyLabels.addAll(newHourlyLabels);

    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // --- HESAPLAMA METOTLARI ---
  double getMetricScore(String metricType, num value) {
    double val = value.toDouble();
    switch (metricType) {
      case 'humidity':
        double deviation = (val - 50).abs();
        return (100 - (deviation * 2.5)).clamp(0.0, 100.0);
      case 'temperature':
        double deviation = (val - 20).abs();
        return (100 - (deviation * 10)).clamp(0.0, 100.0);
      case 'mq135':
        if (val <= 600) return 100.0;
        if (val >= 2500) return 0.0;
        return (100 - ((val - 600) / 1900) * 100).clamp(0.0, 100.0);
      case 'ldr':
        if (val >= 500 && val <= 1000) return 100.0;
        if (val > 1000) return (100 - ((val - 1000) / 2000) * 100).clamp(0.0, 100.0);
        return (100 - ((500 - val) / 400) * 100).clamp(0.0, 100.0);
      default:
        return 0;
    }
  }

  Color getColorFromScore(double score) {
    if (score >= 90) return const Color(0xFF38A169);
    if (score >= 75) return const Color(0xFF68D391);
    if (score >= 60) return const Color(0xFFFBD38D);
    if (score >= 45) return const Color(0xFFF6AD55);
    if (score >= 30) return const Color(0xFFFC8181);
    return const Color(0xFFE53E3E);
  }

  double calculateAirQuality(final hum, final temp, final mq, final lightF) {
    final s1 = getMetricScore('humidity', hum);
    final s2 = getMetricScore('temperature', temp);
    final s3 = getMetricScore('mq135', mq);
    final s4 = getMetricScore('ldr', lightF);
    return ((0.25 * s1) + (0.25 * s2) + (0.4 * s3) + (0.1 * s4)).clamp(0.0, 100.0);
  }

  String getQualityLabel(double score) {
    if (score >= 90) return 'Mükemmel';
    if (score >= 75) return 'Çok İyi';
    if (score >= 60) return 'İyi';
    if (score >= 45) return 'Orta';
    if (score >= 30) return 'Zayıf';
    return 'Kötü';
  }

  Color getQualityColor(double score) => getColorFromScore(score);
}