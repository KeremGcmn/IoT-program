import 'package:intl/intl.dart';

class AppDateUtils {
  static String formatTime(DateTime dateTime) {
    return DateFormat('HH:mm').format(dateTime);
  }
  
  static String formatDate(DateTime dateTime) {
    return DateFormat('dd MMM yyyy').format(dateTime);
  }
  
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('dd MMM yyyy HH:mm').format(dateTime);
  }
  
  static String getCurrentTime() {
    return formatTime(DateTime.now());
  }
  
  static String getCurrentDate() {
    return formatDate(DateTime.now());
  }
  
  static List<String> generateHourlyLabels() {
    final now = DateTime.now();
    final labels = <String>[];
    
    for (int i = 0; i < 8; i++) {
      final hour = now.hour + i;
      final time = DateTime(now.year, now.month, now.day, hour % 24);
      labels.add(formatTime(time));
    }
    
    return labels;
  }
}
