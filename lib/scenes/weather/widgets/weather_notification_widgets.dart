import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../viewmodels/theme_view_model.dart';

Widget buildNotificationSection({
  required ThemeViewModel themeViewModel,
  required List<Map<String, dynamic>> notifications,
  required Function(String) onMarkAsRead,
}) {
  final isDarkMode = themeViewModel.isDarkMode;
  final textColor = isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Son Bildirimler', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: textColor)),
      const SizedBox(height: 12),
      if (notifications.isEmpty)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            color: isDarkMode ? AppColors.darkSurface : AppColors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDarkMode ? 0.2 : 0.05), blurRadius: 10, offset: const Offset(0, 5))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.notifications_off_outlined, color: isDarkMode ? Colors.grey[400] : Colors.grey[500], size: 28),
              const SizedBox(width: 12),
              Text('Henüz yeni bir bildirim yok', style: TextStyle(fontSize: 14, color: isDarkMode ? Colors.grey[400] : Colors.grey[600], fontWeight: FontWeight.w500)),
            ],
          ),
        )
      else
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: notifications.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final notif = notifications[index];
            final key = notif['key'];

            if (key != null) {
              return Dismissible(
                key: Key(key.toString()),
                direction: DismissDirection.horizontal,
                onDismissed: (direction) {
                  onMarkAsRead(key.toString());
                },
                background: Container(
                  decoration: BoxDecoration(color: Colors.green.shade400, borderRadius: BorderRadius.circular(16)),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(left: 20),
                  child: const Icon(Icons.check_circle_outline, color: Colors.white, size: 28),
                ),
                secondaryBackground: Container(
                  decoration: BoxDecoration(color: Colors.green.shade400, borderRadius: BorderRadius.circular(16)),
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.check_circle_outline, color: Colors.white, size: 28),
                ),
                child: buildNotificationCardFromData(themeViewModel, notif),
              );
            } else {
              return buildNotificationCardFromData(themeViewModel, notif);
            }
          },
        ),
    ],
  );
}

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

  final value = data['notification_value'] ?? 'Değer Yok';
  final timeStr = data['formatted_date'] ?? 'Şimdi';

  String title;
  String message;
  IconData icon;
  Color alertColor;

  switch (category) {
    case 0: // Nem
      title = "Nem Uyarısı";
      message = "Nem değeri %$value seviyesine ulaştı.";
      icon = Icons.water_drop;
      alertColor = Colors.orange;
      break;
    case 1: // Sıcaklık
      title = "Sıcaklık Uyarısı";
      message = "Sıcaklık $value°C oldu.";
      icon = Icons.thermostat;
      alertColor = Colors.amber.shade700;
      break;
    case 2: // Hava Kalitesi
      title = "Hava Kalitesi";
      message = "Hava kalitesi $value ppm seviyesinde!";
      icon = Icons.air;
      alertColor = Colors.redAccent;
      break;
    case 3: // LDR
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
}) {
  final isDarkMode = themeViewModel.isDarkMode;
  final baseColor = customColor ?? (isAlert ? Colors.redAccent : AppColors.primary);
  final bgColor = isDarkMode ? AppColors.darkSurface : AppColors.white;
  final iconColor = baseColor;
  final titleColor = isDarkMode ? Colors.white : Colors.black87;
  final msgColor = isDarkMode ? Colors.grey[400] : Colors.grey[700];

  return Container(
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
                      decoration: BoxDecoration(color: baseColor.withValues(alpha: 0.1), shape: BoxShape.circle),
                      child: Icon(icon, color: iconColor, size: 20),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: titleColor)),
                              Text(time, style: TextStyle(fontSize: 12, color: isDarkMode ? Colors.grey[500] : Colors.grey[400])),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(message, style: TextStyle(fontSize: 13, color: msgColor, height: 1.4)),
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
  );
}
