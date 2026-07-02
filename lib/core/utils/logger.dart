import 'package:flutter/foundation.dart';

enum LogLevel {
  debug,
  info,
  warning,
  error,
}

class Logger {
  static const String _tag = 'WeatherApp';
  
  static void debug(String message, {String? tag}) {
    if (kDebugMode) {
      _log(LogLevel.debug, message, tag);
    }
  }
  
  static void info(String message, {String? tag}) {
    _log(LogLevel.info, message, tag);
  }
  
  static void warning(String message, {String? tag}) {
    _log(LogLevel.warning, message, tag);
  }
  
  static void error(String message, {String? tag, dynamic error, StackTrace? stackTrace}) {
    _log(LogLevel.error, message, tag);
    if (error != null && kDebugMode) {
      debugPrint('Error details: $error');
    }
    if (stackTrace != null && kDebugMode) {
      debugPrint('Stack trace: $stackTrace');
    }
  }
  
  static void _log(LogLevel level, String message, String? tag) {
    final timestamp = DateTime.now().toIso8601String();
    final levelName = level.name.toUpperCase();
    final tagName = tag ?? _tag;
    
    // Debug mode'da log yazdır
    if (kDebugMode) {
      debugPrint('[$timestamp] [$levelName] [$tagName] $message');
    }
  }
  
  // API çağrıları için özel logger
  static void apiCall(String endpoint, {Map<String, dynamic>? params}) {
    debug('API Call: $endpoint', tag: 'API');
    if (params != null) {
      debug('Params: $params', tag: 'API');
    }
  }
  
  static void apiResponse(String endpoint, int statusCode, {dynamic response}) {
    if (statusCode >= 200 && statusCode < 300) {
      info('API Success: $endpoint ($statusCode)', tag: 'API');
    } else {
      warning('API Error: $endpoint ($statusCode)', tag: 'API');
    }
    if (response != null && kDebugMode) {
      debug('Response: $response', tag: 'API');
    }
  }
  
  // UI etkileşimleri için logger
  static void userAction(String action, {Map<String, dynamic>? data}) {
    info('User Action: $action', tag: 'UI');
    if (data != null) {
      debug('Action Data: $data', tag: 'UI');
    }
  }
  
  // Performance monitoring
  static void performance(String operation, Duration duration) {
    if (duration.inMilliseconds > 1000) {
      warning('Slow operation: $operation took ${duration.inMilliseconds}ms', tag: 'PERFORMANCE');
    } else {
      debug('Operation: $operation took ${duration.inMilliseconds}ms', tag: 'PERFORMANCE');
    }
  }
}
