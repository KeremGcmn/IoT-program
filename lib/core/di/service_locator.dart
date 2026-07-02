import 'package:get_it/get_it.dart';
import '../../repositories/weather_repository.dart';
import '../../services/weather_service.dart';
import '../../viewmodels/weather_view_model.dart';
import '../../viewmodels/theme_view_model.dart';

final GetIt getIt = GetIt.instance;

class ServiceLocator {
  static void setup() {
    // Services
    getIt.registerLazySingleton<WeatherService>(() => WeatherServiceImpl());
    
    // Repositories
    getIt.registerLazySingleton<WeatherRepository>(
      () => WeatherRepositoryImpl(getIt<WeatherService>()),
    );
    
    // ViewModels
    getIt.registerFactory<WeatherViewModel>(
      () => WeatherViewModel(),
    );
    
    getIt.registerLazySingleton<ThemeViewModel>(
      () => ThemeViewModel(),
    );
  }
  
  static void reset() {
    getIt.reset();
  }
}
