import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../viewmodels/theme_view_model.dart';

void showRecommendationInfo(BuildContext context, String metricType, ThemeViewModel themeViewModel) {
  final isDarkMode = themeViewModel.isDarkMode;

  String title = '';
  IconData icon = Icons.info;
  List<Map<String, String>> recommendations = [];

  switch (metricType) {
    case 'temp':
      title = 'Sıcaklık Önerileri';
      icon = Icons.thermostat;
      recommendations = [
        {'room': 'Bebek Odası', 'val': '20°C - 22°C'},
        {'room': 'Oturma Odası', 'val': '20°C - 22°C'},
        {'room': 'Yatak Odası', 'val': '16°C - 19°C'},
        {'room': 'Mutfak', 'val': '18°C - 20°C'},
        {'room': 'Banyo', 'val': '22°C - 24°C'},
      ];
      break;
    case 'humidity':
      title = 'Nem Önerileri';
      icon = Icons.water_drop;
      recommendations = [
        {'room': 'İdeal Genel', 'val': '%40 - %60'},
        {'room': 'Bebek Odası', 'val': '%50 - %60'},
        {'room': 'Küf Riski', 'val': '%60 üzeri'},
      ];
      break;
    case 'gas':
      title = 'Hava Kalitesi (MQ135)';
      icon = Icons.air;
      recommendations = [
        {'room': 'Temiz Hava', 'val': '< 600 ppm'},
        {'room': 'Havalandırma Gerekli', 'val': '> 1000 ppm'},
      ];
      break;
    case 'light':
      title = 'Işık (LDR) Değerleri';
      icon = Icons.lightbulb;
      recommendations = [
        {'room': 'Karanlık', 'val': '0 - 500'},
        {'room': 'Aydınlık', 'val': '1000+'},
      ];
      break;
  }

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDarkMode ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 28),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ...recommendations.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item['room']!,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: isDarkMode ? Colors.grey[400] : Colors.grey[700],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        item['val']!,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                  foregroundColor: isDarkMode ? Colors.white : Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text('Anlaşıldı'),
              ),
            ),
          ],
        ),
      );
    },
  );
}
