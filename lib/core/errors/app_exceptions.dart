abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;
  
  const AppException(this.message, {this.code, this.originalError});
  
  @override
  String toString() => 'AppException: $message';
}

class NetworkException extends AppException {
  const NetworkException(super.message, {super.code, super.originalError});
}

class ApiException extends AppException {
  const ApiException(super.message, {super.code, super.originalError});
}

class ValidationException extends AppException {
  const ValidationException(super.message, {super.code, super.originalError});
}

class CacheException extends AppException {
  const CacheException(super.message, {super.code, super.originalError});
}

class LocationException extends AppException {
  const LocationException(super.message, {super.code, super.originalError});
}

class WeatherException extends AppException {
  const WeatherException(super.message, {super.code, super.originalError});
}
