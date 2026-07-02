import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../viewmodels/theme_view_model.dart';
import '../../../viewmodels/weather_view_model.dart';
import '../../../widgets/gauge_chart_painter.dart';
import '../../weather_detail/weather_detail_screen.dart';
import '../helpers/weather_helpers.dart';

Widget buildInfoPlaceholder(Color textColor, String message) {
  return Container(
    width: double.infinity,
    height: 300,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: textColor.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: textColor.withValues(alpha: 0.1)),
    ),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.device_unknown, size: 48, color: textColor.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          Text(message, style: TextStyle(color: textColor.withValues(alpha: 0.8), fontSize: 16, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

Widget buildAirQualityGauge({
  required BuildContext context,
  required ThemeViewModel themeViewModel,
  required String humidity,
  required String temperature,
  required String airGas,
  required String lightPower,
}) {
  final weatherViewModel = Provider.of<WeatherViewModel>(context, listen: false);
  final qualityScore = weatherViewModel.calculateAirQuality(
      extractNumber(humidity), extractNumber(temperature), extractNumber(airGas), extractNumber(lightPower)
  );
  final qualityLabel = weatherViewModel.getQualityLabel(qualityScore);
  final qualityColor = weatherViewModel.getQualityColor(qualityScore);

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: themeViewModel.isDarkMode ? AppColors.darkSurface : AppColors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: themeViewModel.isDarkMode ? 0.2 : 0.05), blurRadius: 10, offset: const Offset(0, 5))],
    ),
    child: Column(
      children: [
        Text('Hava Kalitesi', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: themeViewModel.isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface)),
        const SizedBox(height: 8),
        Text('Nem, sıcaklık, hava gaz kalitesi ve ışık değerlerine göre', style: TextStyle(fontSize: 12, color: themeViewModel.isDarkMode ? AppColors.grey400 : AppColors.grey600)),
        const SizedBox(height: 32),
        Center(child: SizedBox(height: 220, width: 220, child: CustomPaint(painter: GaugeChartPainter(percentage: qualityScore, startColor: Colors.red, endColor: Colors.green)))),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(color: qualityColor.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20), border: Border.all(color: qualityColor, width: 2)),
          child: Text(qualityLabel, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: qualityColor)),
        ),
        const SizedBox(height: 16),
        Text('Tüm parametreler ideal aralıkta', style: TextStyle(fontSize: 12, color: themeViewModel.isDarkMode ? AppColors.grey400 : AppColors.grey600)),
        const SizedBox(height: 25)
      ],
    ),
  );
}

Widget buildMainWeatherCard({
  required WeatherViewModel viewModel,
  required ThemeViewModel themeViewModel,
  required String? selectedDeviceId,
  required String temperature,
}) {
  final isDarkMode = themeViewModel.isDarkMode;
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      gradient: themeViewModel.isDarkMode
          ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF2D3748), Color(0xFF1A202C)])
          : const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF667eea), Color(0xFF764ba2)]),
      borderRadius: BorderRadius.circular(30),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDarkMode ? 0.3 : 0.1), blurRadius: 20, offset: const Offset(0, 10))],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(child: Text('Cihaz ID: ${selectedDeviceId ?? 'Seçilmedi'}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white70), overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 8),
          const Icon(Icons.check_circle, color: Colors.greenAccent, size: 18),
        ]),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(viewModel.currentCity, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.white)),
          Text(temperature, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white)),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          const Icon(Icons.wb_sunny, size: 32, color: Colors.white),
          const SizedBox(width: 12),
          Text(viewModel.currentCondition, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.white)),
        ]),
      ],
    ),
  );
}

Widget buildErrorCard(WeatherViewModel viewModel, ThemeViewModel themeViewModel, VoidCallback onRetry) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.red[200]!)),
    child: Column(
      children: [
        Icon(Icons.error_outline, color: Colors.red[600], size: 48),
        const SizedBox(height: 16),
        Text(viewModel.errorMessage, style: TextStyle(color: Colors.red[700], fontSize: 16, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: onRetry, child: const Text('Tekrar Dene')),
      ],
    ),
  );
}

Widget buildInfoCard({
  required BuildContext context,
  required String label,
  required String value,
  required IconData icon,
  required String metricType,
  required String userId,
  required String deviceId,
  required ThemeViewModel themeViewModel,
}) {
  final weatherViewModel = Provider.of<WeatherViewModel>(context, listen: false);
  final num metricValue = extractNumber(value);
  final double score = weatherViewModel.getMetricScore(metricType, metricValue);
  final Color scoreColor = weatherViewModel.getColorFromScore(score);

  return GestureDetector(
    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => WeatherDetailScreen(title: label, icon: icon, metricType: metricType, userId: userId, deviceId: deviceId))),
    child: Container(
      decoration: BoxDecoration(color: themeViewModel.isDarkMode ? AppColors.darkSurface : AppColors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: themeViewModel.isDarkMode ? 0.2 : 0.05), blurRadius: 10, offset: const Offset(0, 5))]),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: themeViewModel.isDarkMode ? AppColors.primaryLight : AppColors.primary, size: 24),
                const SizedBox(height: 8),
                Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: themeViewModel.isDarkMode ? AppColors.grey400 : AppColors.grey600), textAlign: TextAlign.center),
                const SizedBox(height: 4),
                Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: themeViewModel.isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface), textAlign: TextAlign.center),
              ],
            ),
          ),
          buildHealthBarFilling(score, scoreColor),
        ],
      ),
    ),
  );
}

Widget buildHealthBarFilling(double score, Color scoreColor) {
  final double normalizedScore = score.clamp(0.0, 100.0) / 100.0;
  return ClipRRect(
    borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20)),
    child: Container(
      height: 5,
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: normalizedScore,
        child: Container(
          height: 5,
          decoration: BoxDecoration(color: scoreColor, gradient: LinearGradient(colors: [scoreColor.withValues(alpha: 0.8), scoreColor])),
        ),
      ),
    ),
  );
}
