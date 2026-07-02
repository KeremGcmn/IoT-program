import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/logger.dart';

class ThemeViewModel extends ChangeNotifier {
  static const String _themeKey = 'app_theme';
  AppTheme _currentTheme = AppTheme.light; // Varsayılan light
  
  ThemeViewModel() {
    _loadTheme();
  }
  
  AppTheme get currentTheme => _currentTheme;
  
  String get currentThemeName => _currentTheme.displayName;
  
  bool get isDarkMode => _currentTheme == AppTheme.dark;
  bool get isLightMode => _currentTheme == AppTheme.light;
  bool get isSystemMode => _currentTheme == AppTheme.system;
  
  ThemeMode get themeMode {
    switch (_currentTheme) {
      case AppTheme.light:
        return ThemeMode.light;
      case AppTheme.dark:
        return ThemeMode.dark;
      case AppTheme.system:
        return ThemeMode.system;
    }
  }
  
  // SharedPreferences'tan tema yükle
  Future<void> _loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeString = prefs.getString(_themeKey);
      
      if (themeString != null) {
        _currentTheme = AppTheme.values.firstWhere(
          (theme) => theme.name == themeString,
          orElse: () => AppTheme.light,
        );
        Logger.info('Theme loaded from storage: ${_currentTheme.displayName}');

        Future.microtask(() => notifyListeners());
      }
    } catch (e) {
      Logger.error('Error loading theme', error: e);
      // Hata durumunda varsayılan temayı kullan
      _currentTheme = AppTheme.light;
    }
  }
  
  // Temayı kaydet ve uygula
  Future<void> setTheme(AppTheme theme) async {
    if (_currentTheme != theme) {
      final oldTheme = _currentTheme;
      _currentTheme = theme;
      
      // SharedPreferences'a kaydet
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_themeKey, theme.name);
        Logger.userAction('setTheme', data: {
          'oldTheme': oldTheme.displayName,
          'newTheme': theme.displayName,
          'savedToStorage': true,
        });
      } catch (e) {
        Logger.error('Error saving theme', error: e);
      }
      
      notifyListeners();
    }
  }
  
  void toggleTheme() {
    switch (_currentTheme) {
      case AppTheme.light:
        setTheme(AppTheme.dark);
        break;
      case AppTheme.dark:
        setTheme(AppTheme.system);
        break;
      case AppTheme.system:
        setTheme(AppTheme.light);
        break;
    }
  }
  
  // Tema değişikliğini zorla tetikle
  void forceThemeUpdate() {
    Logger.info('Force theme update triggered');
    notifyListeners();
  }
  
  List<AppTheme> get availableThemes => AppTheme.values;
}
