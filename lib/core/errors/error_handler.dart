import 'package:flutter/foundation.dart';
import 'app_exceptions.dart';

class ErrorHandler {
  static void handleError(dynamic error, {String? context}) {
    if (kDebugMode) {
      print('Error in $context: $error');
    }
    
    // Burada gerçek bir error tracking servisi (Firebase Crashlytics, Sentry vb.) kullanılabilir
    // _trackError(error, context);
  }
  
  static String getErrorMessage(dynamic error) {
    if (error is AppException) {
      return error.message;
    }
    
    if (error is NetworkException) {
      return 'Ağ bağlantısı hatası. Lütfen internet bağlantınızı kontrol edin.';
    }
    
    if (error is ApiException) {
      return 'API hatası: ${error.message}';
    }
    
    if (error is ValidationException) {
      return 'Geçersiz veri: ${error.message}';
    }
    
    if (error is LocationException) {
      return 'Konum hatası: ${error.message}';
    }
    
    if (error is WeatherException) {
      return 'Hava durumu hatası: ${error.message}';
    }
    
    return 'Beklenmeyen bir hata oluştu. Lütfen tekrar deneyin.';
  }
  
  static bool isNetworkError(dynamic error) {
    return error is NetworkException || 
           (error.toString().contains('network') || 
            error.toString().contains('connection'));
  }
  
  static bool isValidationError(dynamic error) {
    return error is ValidationException;
  }
  
  // Gerçek uygulamada error tracking servisi entegrasyonu
  // static void _trackError(dynamic error, String? context) {
  //   FirebaseCrashlytics.instance.recordError(error, null, fatal: false);
  // }
}
