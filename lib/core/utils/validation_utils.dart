class ValidationUtils {
  static bool isValidCity(String city) {
    return city.isNotEmpty && city.length >= 2;
  }
  
  static bool isValidTemperature(int temperature) {
    return temperature >= -50 && temperature <= 60;
  }
  
  static bool isValidHumidity(int humidity) {
    return humidity >= 0 && humidity <= 100;
  }
  
  static bool isValidPressure(int pressure) {
    return pressure >= 800 && pressure <= 1200;
  }
  
  static bool isValidWindSpeed(double windSpeed) {
    return windSpeed >= 0 && windSpeed <= 200;
  }
  
  static String? validateCity(String? city) {
    if (city == null || city.isEmpty) {
      return 'Şehir adı boş olamaz';
    }
    if (city.length < 2) {
      return 'Şehir adı en az 2 karakter olmalıdır';
    }
    return null;
  }
}
