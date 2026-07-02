import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'weather/weather_screen.dart';
import 'settings/settings_screen.dart';
import 'notifications/notifications_screen.dart'; // YENİ: Import eklendi
import '../core/theme/app_colors.dart';
import '../viewmodels/theme_view_model.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  // YENİ: Ekran listesine NotificationsScreen eklendi (Index 1)
  final List<Widget> _screens = [
    const WeatherScreen(),
    const NotificationsScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeViewModel>(
      builder: (context, themeViewModel, child) {
        // Navbar için dinamik renk paleti (tema ayarlarına göre)
        final isDarkMode = themeViewModel.isDarkMode;
        final backgroundColor = isDarkMode ? AppColors.grey800 : AppColors.white;
        final shadowColor = isDarkMode
            ? AppColors.black.withValues(alpha: 0.3)
            : AppColors.grey200.withValues(alpha: 0.5);
        final activeColor = AppColors.primary;
        final inactiveColor = isDarkMode ? AppColors.grey400 : AppColors.grey600;

        return Scaffold(
          extendBody: true,
          body: Stack(
            children: [
              // Sayfa geçişlerinde state'i korumak için IndexedStack kullanılıyor
              IndexedStack(
                index: _currentIndex,
                children: _screens,
              ),

              // Floating NavBar
              Positioned(
                left: 20,
                right: 20,
                bottom: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: shadowColor,
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      // 1. ANASAYFA BUTONU (Index 0)
                      _buildNavItem(
                        index: 0,
                        icon: Icons.home_outlined,
                        activeIcon: Icons.home,
                        label: 'Anasayfa',
                        activeColor: activeColor,
                        inactiveColor: inactiveColor,
                      ),

                      // 2. BİLDİRİMLER BUTONU (Index 1) - YENİ EKLENDİ
                      _buildNavItem(
                        index: 1,
                        icon: Icons.notifications_outlined,
                        activeIcon: Icons.notifications,
                        label: 'Bildirimler',
                        activeColor: activeColor,
                        inactiveColor: inactiveColor,
                      ),

                      // 3. AYARLAR BUTONU (Index 2) - Index güncellendi
                      _buildNavItem(
                        index: 2,
                        icon: Icons.settings_outlined,
                        activeIcon: Icons.settings,
                        label: 'Ayarlar',
                        activeColor: activeColor,
                        inactiveColor: inactiveColor,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required Color activeColor,
    required Color inactiveColor,
  }) {
    final isSelected = _currentIndex == index;

    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? activeColor : inactiveColor,
              size: 26,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}