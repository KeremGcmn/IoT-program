import '../models/weather_data.dart';
import '../models/hourly_weather.dart';
import '../core/errors/app_exceptions.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/logger.dart';

abstract class WeatherService {
  Future<WeatherData> getCurrentWeather(String city);
  Future<List<HourlyWeather>> getHourlyWeather(String city);
  Future<String> getWeatherAnalysis(String city);
}

class WeatherServiceImpl implements WeatherService {
  @override
  Future<WeatherData> getCurrentWeather(String city) async {
    try {
      Logger.info('Fetching current weather for $city');
      
      // Simulate API delay
      await Future.delayed(AppConstants.shortAnimation);
      
      // TODO: Replace with real API call
      // final response = await http.get(
      //   Uri.parse('${AppConstants.baseUrl}/current.json?key=${AppConstants.apiKey}&q=$city&lang=tr'),
      //   headers: {'Content-Type': 'application/json'},
      // );
      
      // Mock data for now
      return WeatherData(
        city: city,
        temperature: AppConstants.defaultTemperature,
        condition: AppConstants.defaultCondition,
        icon: 'sunny',
        humidity: 65,
        lightFlux: AppConstants.defaultLightFlux,
        mq135: 450.0,
      );
    } catch (e) {
      Logger.error('Error fetching current weather', error: e);
      throw NetworkException('Hava durumu verileri alınamadı');
    }
  }
  
  @override
  Future<List<HourlyWeather>> getHourlyWeather(String city) async {
    try {
      Logger.info('Fetching hourly weather for $city');
      
      // Simulate API delay
      await Future.delayed(AppConstants.mediumAnimation);
      
      // TODO: Replace with real API call
      // final response = await http.get(
      //   Uri.parse('${AppConstants.baseUrl}/forecast.json?key=${AppConstants.apiKey}&q=$city&days=1&lang=tr'),
      //   headers: {'Content-Type': 'application/json'},
      // );
      
      // Mock data for now
      return [
        HourlyWeather(time: '09:00', temperature: 24, humidity: 65, mq135: 450.0, lightFlux: 850.0),
        HourlyWeather(time: '10:00', temperature: 26, humidity: 70, mq135: 460.0, lightFlux: 880.0),
        HourlyWeather(time: '11:00', temperature: 25, humidity: 75, mq135: 470.0, lightFlux: 900.0),
        HourlyWeather(time: '12:00', temperature: 22, humidity: 78, mq135: 455.0, lightFlux: 920.0),
        HourlyWeather(time: '13:00', temperature: 21, humidity: 76, mq135: 445.0, lightFlux: 910.0),
        HourlyWeather(time: '14:00', temperature: 20, humidity: 70, mq135: 440.0, lightFlux: 890.0),
        HourlyWeather(time: '15:00', temperature: 19, humidity: 68, mq135: 435.0, lightFlux: 870.0),
        HourlyWeather(time: '16:00', temperature: 18, humidity: 65, mq135: 430.0, lightFlux: 850.0),
      ];
    } catch (e) {
      Logger.error('Error fetching hourly weather', error: e);
      throw NetworkException('Saatlik hava durumu verileri alınamadı');
    }
  }
  
  @override
  Future<String> getWeatherAnalysis(String city) async {
    try {
      Logger.info('Fetching weather analysis for $city');
      
      // Simulate API delay
      await Future.delayed(AppConstants.longAnimation);
      
      // TODO: Replace with Gemini API call
      // final response = await http.post(
      //   Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=${AppConstants.geminiApiKey}'),
      //   headers: {'Content-Type': 'application/json'},
      //   body: jsonEncode({
      //     'contents': [{
      //       'parts': [{'text': 'Bugün $city için hava durumu analizi yap'}]
      //     }]
      //   }),
      // );
      
      // Mock analysis for now
      return "Bugün $city'de güneşli bir gün bekleniyor. Hafif rüzgar var ve nem oranı normal seviyelerde. Dışarı çıkmak için ideal bir gün!";
    } catch (e) {
      Logger.error('Error fetching weather analysis', error: e);
      throw ApiException('Hava durumu analizi alınamadı');
    }
  }
}
