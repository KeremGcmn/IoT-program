import '../models/weather_data.dart';
import '../models/hourly_weather.dart';

class WeatherApiService {
  // TODO: Gerçek API entegrasyonu için gerekli
  // static const String _baseUrl = 'https://api.weatherapi.com/v1';
  // static const String _apiKey = 'YOUR_API_KEY_HERE';
  
  // Mock veri - gerçek API entegrasyonu için hazır
  static Future<WeatherData> getCurrentWeather(String city) async {
    // TODO: Gerçek API çağrısı burada yapılacak
    // final response = await http.get(
    //   Uri.parse('$_baseUrl/current.json?key=$_apiKey&q=$city&lang=tr')
    // );
    
    // Şu an mock veri döndürüyoruz
    await Future.delayed(const Duration(seconds: 1)); // API çağrısını simüle et
    
    return WeatherData(
      city: city,
      temperature: 24,
      condition: 'Güneşli',
      icon: 'sunny',
      humidity: 65,
      lightFlux: 850.0,
      mq135: 450.0,
    );
  }
  
  static Future<List<HourlyWeather>> getHourlyWeather(String city) async {
    // TODO: Gerçek API çağrısı burada yapılacak
    // final response = await http.get(
    //   Uri.parse('$_baseUrl/forecast.json?key=$_apiKey&q=$city&days=1&lang=tr')
    // );
    
    // Şu an mock veri döndürüyoruz
    await Future.delayed(const Duration(seconds: 1)); // API çağrısını simüle et
    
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
  }
  
  // Gemini AI API entegrasyonu için hazır fonksiyon
  static Future<String> getWeatherAnalysis(String city) async {
    // TODO: Gemini API entegrasyonu burada yapılacak
    // Bu fonksiyon hava durumu analizi ve öneriler için kullanılacak
    
    await Future.delayed(const Duration(seconds: 2)); // API çağrısını simüle et
    
    return "Bugün $city'de güneşli bir gün bekleniyor. Hafif rüzgar var ve nem oranı normal seviyelerde.";
  }
}
