import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF667eea);
  static const Color primaryLight = Color(0xFF9BB5FF);
  static const Color primaryDark = Color(0xFF4A5BB8);
  
  // Secondary Colors
  static const Color secondary = Color(0xFF764ba2);
  static const Color secondaryLight = Color(0xFFA67BC4);
  static const Color secondaryDark = Color(0xFF4A2C5A);
  
  // Accent Colors
  static const Color accent = Color(0xFF4CAF50);
  static const Color accentLight = Color(0xFF81C784);
  static const Color accentDark = Color(0xFF388E3C);
  
  // Status Colors
  static const Color success = Color(0xFF38A169);
  static const Color warning = Color(0xFFF6AD55);
  static const Color error = Color(0xFFE53E3E);
  static const Color info = Color(0xFF3182CE);
  
  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey50 = Color(0xFFF7FAFC);
  static const Color grey100 = Color(0xFFEDF2F7);
  static const Color grey200 = Color(0xFFE2E8F0);
  static const Color grey300 = Color(0xFFCBD5E0);
  static const Color grey400 = Color(0xFFA0AEC0);
  static const Color grey500 = Color(0xFF718096);
  static const Color grey600 = Color(0xFF4A5568);
  static const Color grey700 = Color(0xFF2D3748);
  static const Color grey800 = Color(0xFF1A202C);
  static const Color grey900 = Color(0xFF171923);
  
  // Weather Specific Colors
  static const Color sunny = Color(0xFFFFD700);
  static const Color cloudy = Color(0xFFB0BEC5);
  static const Color rainy = Color(0xFF64B5F6);
  static const Color stormy = Color(0xFF424242);
  
  // Gradient Colors
  static const List<Color> primaryGradient = [primary, secondary];
  static const List<Color> sunnyGradient = [Color(0xFFFFD700), Color(0xFFFFA726)];
  static const List<Color> cloudyGradient = [Color(0xFFB0BEC5), Color(0xFF90A4AE)];
  static const List<Color> rainyGradient = [Color(0xFF64B5F6), Color(0xFF42A5F5)];
  static const List<Color> stormyGradient = [Color(0xFF424242), Color(0xFF212121)];
  
  // Chart Colors
  static const List<Color> chartColors = [
    primary,
    accent,
    warning,
    info,
    secondary,
  ];
  
  // Semantic Colors
  static const Color background = grey50;
  static const Color surface = white;
  static const Color onSurface = grey800;
  static const Color onBackground = grey800;
  
  // Theme specific colors
  static const Color lightBackground = grey50;
  static const Color lightSurface = white;
  static const Color lightOnSurface = grey800;
  
  static const Color darkBackground = grey900;
  static const Color darkSurface = grey800;
  static const Color darkOnSurface = grey100;
  
  // Shadow Colors
  static const Color shadowLight = Color(0x1A000000);
  static const Color shadowMedium = Color(0x33000000);
  static const Color shadowDark = Color(0x4D000000);
}
