import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/di/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'core/utils/logger.dart';
import 'firebase_options.dart';

import 'viewmodels/weather_view_model.dart';
import 'viewmodels/theme_view_model.dart';

import 'scenes/splash_screen.dart';
import 'scenes/login_screen.dart';
import 'scenes/main_navigation.dart';

void main() async {
  // Flutter binding'i başlat
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Firebase'i başlat
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // Dependency injection setup
    ServiceLocator.setup();
    
    Logger.info('App starting...');
  } catch (e, stackTrace) {
    Logger.error('Error initializing app', error: e, stackTrace: stackTrace);
  }
  
  // Error handling ekle
  FlutterError.onError = (FlutterErrorDetails details) {
    Logger.error('Flutter error', error: details.exception, stackTrace: details.stack);
  };
  
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => getIt<WeatherViewModel>(),
        ),
        ChangeNotifierProvider(
          create: (context) => getIt<ThemeViewModel>(),
        ),
      ],
      child: Consumer<ThemeViewModel>(
        builder: (context, themeViewModel, child) {
          return MaterialApp(
            title: AppConstants.appName,
            theme: AppThemeData.lightTheme,
            darkTheme: AppThemeData.darkTheme,
            themeMode: themeViewModel.themeMode,
            debugShowCheckedModeBanner: false,

            // Uygulama açılışı
            home: const SplashScreen(),

            // Splash -> Login, Login -> Main (istersen named de kullanırsın)
            routes: {
              '/login': (context) => const LoginScreen(),
              '/main': (context) => const MainNavigation(),
            },
          );
        },
      ),
    );
  }
}
