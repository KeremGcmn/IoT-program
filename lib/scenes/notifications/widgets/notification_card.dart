import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../viewmodels/theme_view_model.dart';

Widget buildNotificationCardFromData(ThemeViewModel themeViewModel, Map<String, dynamic> data) {
  int category = 0;
  if (data['notification_category'] != null) {
    final rawCat = data['notification_category'];
    if (rawCat is int) {
      category = rawCat;
    } else if (rawCat is String) {
      category = int.tryParse(rawCat) ?? 0;
    }
  }

  final value = data['notification_value'] ?? '';
  final timeStr = data['formatted_date'] ?? '';
  final isRead = data['is_read'] == true;

  String title;
  String message;
  IconData icon;
  Color alertColor;

  switch (category) {
    case 0:
      title = "Nem Uyarısı";
      message = "Nem değeri %$value seviyesine ulaştı.";
      icon = Icons.water_drop;
      alertColor = Colors.orange;
      break;
    case 1:
      title = "Sıcaklık Uyarısı";
      message = "Sıcaklık $value°C oldu.";
      icon = Icons.thermostat;
      alertColor = Colors.amber.shade700;
      break;
    case 2:
      title = "Hava Kalitesi";
      message = "Hava kalitesi $value ppm seviyesinde!";
      icon = Icons.air;
      alertColor = Colors.redAccent;
      break;
    case 3:
      title = "Işık Seviyesi";
      message = "Ortam ışık seviyesi $value.";
      icon = Icons.lightbulb;
      alertColor = Colors.green;
      break;
    default:
      title = "Bildirim";
      message = "Yeni bir değer algılandı: $value";
      icon = Icons.notifications_active;
      alertColor = Colors.grey;
  }

  return buildNotificationCard(
    themeViewModel: themeViewModel,
    title: title,
    message: message,
    time: timeStr,
    isAlert: true,
    icon: icon,
    customColor: alertColor,
    isRead: isRead,
  );
}

Widget buildNotificationCard({
  required ThemeViewModel themeViewModel,
  required String title,
  required String message,
  required String time,
  required bool isAlert,
  required IconData icon,
  Color? customColor,
  bool isRead = false,
}) {
  final isDarkMode = themeViewModel.isDarkMode;
  final double opacity = isRead ? 0.5 : 1.0;
  final baseColor = customColor ?? (isAlert ? Colors.redAccent : AppColors.primary);
  final bgColor = isDarkMode ? AppColors.darkSurface : AppColors.white;
  final iconColor = baseColor;
  final titleColor = isDarkMode ? Colors.white : Colors.black87;
  final msgColor = isDarkMode ? Colors.grey[400] : Colors.grey[700];

  return Opacity(
    opacity: opacity,
    child: Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDarkMode ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: baseColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: baseColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, color: iconColor, size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  title,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: titleColor,
                                  ),
                                ),
                                Text(
                                  time,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDarkMode ? Colors.grey[500] : Colors.grey[400],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              message,
                              style: TextStyle(
                                fontSize: 14,
                                color: msgColor,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
