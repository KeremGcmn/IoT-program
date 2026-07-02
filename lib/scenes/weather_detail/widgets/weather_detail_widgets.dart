import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../viewmodels/theme_view_model.dart';
import '../../../widgets/line_chart_painter.dart';
import '../viewmodels/weather_detail_view_model.dart';

Widget buildStatItem(String label, String value, IconData icon, ThemeViewModel themeViewModel) {
  return Column(
    children: [
      Icon(icon, color: AppColors.primary, size: 18),
      const SizedBox(height: 4),
      Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: themeViewModel.isDarkMode ? AppColors.grey400 : AppColors.grey600)),
      const SizedBox(height: 2),
      Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: themeViewModel.isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface)),
    ],
  );
}

Widget buildChartCard({
  required String cardTitle,
  required List<double> data,
  required List<String> labels,
  required double average,
  required double maxVal,
  required double minVal,
  required String unit,
  required ThemeViewModel themeViewModel,
  WeatherDetailViewModel? viewModel,
  bool showDailyPagination = false,
  bool showWeeklyPagination = false,
}) {

  final totalRecords = data.length;
  final intData = data.map((e) => e.toInt()).toList();

  return Padding(
    padding: const EdgeInsets.only(bottom: 20.0),
    child: Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: themeViewModel.isDarkMode ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: themeViewModel.isDarkMode ? Colors.black.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(cardTitle, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: themeViewModel.isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface)),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              buildStatItem('Ort.', '${average.toStringAsFixed(1)} $unit', Icons.analytics_outlined, themeViewModel),
              Container(width: 1, height: 40, color: themeViewModel.isDarkMode ? AppColors.grey700 : AppColors.grey200),
              buildStatItem('Max', '${maxVal.toStringAsFixed(1)} $unit', Icons.arrow_upward, themeViewModel),
              Container(width: 1, height: 40, color: themeViewModel.isDarkMode ? AppColors.grey700 : AppColors.grey200),
              buildStatItem('Min', '${minVal.toStringAsFixed(1)} $unit', Icons.arrow_downward, themeViewModel),
            ],
          ),
          const SizedBox(height: 20),

          if (showDailyPagination && viewModel != null) buildDailyPaginationControls(viewModel, themeViewModel),
          if (showWeeklyPagination && viewModel != null) buildWeeklyPaginationControls(viewModel, themeViewModel),

          if ((showDailyPagination || showWeeklyPagination) && viewModel != null) const SizedBox(height: 10),

          Container(
            width: double.infinity,
            height: 180,
            decoration: BoxDecoration(
              color: themeViewModel.isDarkMode ? AppColors.grey800.withValues(alpha: 0.3) : AppColors.grey50,
              borderRadius: BorderRadius.circular(16),
            ),
            child: totalRecords == 0
                ? Center(child: Text("Seçilen zaman diliminde veri bulunamadı.", style: TextStyle(color: themeViewModel.isDarkMode ? AppColors.grey400 : AppColors.grey600)))
                : totalRecords < 2
                ? Center(child: Text("Grafik için yeterli veri yok (min 2).", style: TextStyle(color: themeViewModel.isDarkMode ? AppColors.grey400 : AppColors.grey600)))
                : CustomPaint(
            size: Size.infinite,
            painter: LineChartPainter(data: intData, metric: cardTitle, lineColor: AppColors.primary, fillColor: AppColors.primary),
          ),
          ),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: labels.map((label) => Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: themeViewModel.isDarkMode ? AppColors.grey400 : AppColors.grey600))).toList(),
          ),
        ],
      ),
    ),
  );
}

Widget buildDailyPaginationControls(WeatherDetailViewModel viewModel, ThemeViewModel themeViewModel) {
  final textColor = themeViewModel.isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface;
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      TextButton.icon(
        onPressed: viewModel.goToPreviousPage,
        icon: Icon(Icons.arrow_back_ios, size: 16),
        label: Text('Önceki'),
        style: TextButton.styleFrom(foregroundColor: AppColors.primary, disabledForegroundColor: themeViewModel.isDarkMode ? AppColors.grey700 : AppColors.grey400),
      ),
      Text('Sayfa ${viewModel.dailyCurrentDisplayPage}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textColor)),
      TextButton.icon(
        onPressed: viewModel.isDailyLastPage ? null : viewModel.goToNextPage,
        icon: Text('Sonraki'),
        label: Icon(Icons.arrow_forward_ios, size: 16),
        style: TextButton.styleFrom(foregroundColor: AppColors.primary, disabledForegroundColor: themeViewModel.isDarkMode ? AppColors.grey700 : AppColors.grey400),
      ),
    ],
  );
}

Widget buildWeeklyPaginationControls(WeatherDetailViewModel viewModel, ThemeViewModel themeViewModel) {
  final textColor = themeViewModel.isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface;
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      TextButton.icon(
        onPressed: viewModel.isWeeklyFirstPage ? null : viewModel.goToPreviousDay,
        icon: Icon(Icons.arrow_back, size: 16),
        label: Text('Önceki Gün'),
        style: TextButton.styleFrom(foregroundColor: AppColors.secondary, disabledForegroundColor: themeViewModel.isDarkMode ? AppColors.grey700 : AppColors.grey400),
      ),
      Text(viewModel.weeklyPageTitle, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textColor)),
      TextButton.icon(
        onPressed: viewModel.isWeeklyLastPage ? null : viewModel.goToNextDay,
        icon: Text('Sonraki Gün'),
        label: Icon(Icons.arrow_forward, size: 16),
        style: TextButton.styleFrom(foregroundColor: AppColors.secondary, disabledForegroundColor: themeViewModel.isDarkMode ? AppColors.grey700 : AppColors.grey400),
      ),
    ],
  );
}
