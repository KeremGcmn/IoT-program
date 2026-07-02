import '../models/weather_data.dart';
import '../models/hourly_weather.dart';
import '../core/errors/app_exceptions.dart';
import '../core/utils/logger.dart';
import '../services/weather_service.dart';

abstract class WeatherRepository {
  Future<WeatherData> getCurrentWeather(String city);
  Future<List<HourlyWeather>> getHourlyWeather(String city);
  Future<String> getWeatherAnalysis(String city);
}

class WeatherRepositoryImpl implements WeatherRepository {
  final WeatherService _weatherService;
  
  WeatherRepositoryImpl(this._weatherService);
  
  @override
  Future<WeatherData> getCurrentWeather(String city) async {
    try {
      Logger.apiCall('getCurrentWeather', params: {'city': city});
      final startTime = DateTime.now();
      
      final weatherData = await _weatherService.getCurrentWeather(city);
      
      final duration = DateTime.now().difference(startTime);
      Logger.performance('getCurrentWeather', duration);
      Logger.apiResponse('getCurrentWeather', 200);
      
      return weatherData;
    } on NetworkException {
      rethrow;
    } on ApiException {
      rethrow;
    } catch (e) {
      Logger.error('Error in getCurrentWeather', error: e);
      throw WeatherException('Hava durumu verileri alınamadı: $e');
    }
  }
  
  @override
  Future<List<HourlyWeather>> getHourlyWeather(String city) async {
    try {
      Logger.apiCall('getHourlyWeather', params: {'city': city});
      final startTime = DateTime.now();
      
      final hourlyData = await _weatherService.getHourlyWeather(city);
      
      final duration = DateTime.now().difference(startTime);
      Logger.performance('getHourlyWeather', duration);
      Logger.apiResponse('getHourlyWeather', 200);
      
      return hourlyData;
    } on NetworkException {
      rethrow;
    } on ApiException {
      rethrow;
    } catch (e) {
      Logger.error('Error in getHourlyWeather', error: e);
      throw WeatherException('Saatlik hava durumu verileri alınamadı: $e');
    }
  }
  
  @override
  Future<String> getWeatherAnalysis(String city) async {
    try {
      Logger.apiCall('getWeatherAnalysis', params: {'city': city});
      final startTime = DateTime.now();
      
      final analysis = await _weatherService.getWeatherAnalysis(city);
      
      final duration = DateTime.now().difference(startTime);
      Logger.performance('getWeatherAnalysis', duration);
      Logger.apiResponse('getWeatherAnalysis', 200);
      
      return analysis;
    } on NetworkException {
      rethrow;
    } on ApiException {
      rethrow;
    } catch (e) {
      Logger.error('Error in getWeatherAnalysis', error: e);
      throw WeatherException('Hava durumu analizi alınamadı: $e');
    }
  }
}
