class AppConstants {
  // API Constants
  static const String baseUrl = 'https://api.weatherapi.com/v1';
  static const String apiKey = 'YOUR_API_KEY_HERE';
  static const String geminiApiKey = 'YOUR_GEMINI_API_KEY_HERE';
  
  // App Info
  static const String appName = 'Hava Durumu';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Profesyonel hava durumu uygulaması';
  
  // Default Values
  static const String defaultCity = 'İstanbul';
  static const int defaultTemperature = 24;
  static const String defaultCondition = 'Güneşli';
  static const double defaultLightFlux = 800;
  // UI Constants
  static const double borderRadius = 16.0;
  static const double cardBorderRadius = 20.0;
  static const double buttonBorderRadius = 12.0;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
  
  // API Timeouts
  static const Duration apiTimeout = Duration(seconds: 10);
  static const Duration refreshInterval = Duration(minutes: 5);
  
  // Chart Constants
  static const double chartHeight = 120.0;
  static const double chartPadding = 20.0;
  static const double pointRadius = 4.0;
  static const double lineWidth = 3.0;
  
  // Navigation
  static const int homeIndex = 0;
  static const int settingsIndex = 1;
}
