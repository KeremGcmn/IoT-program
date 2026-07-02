import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/theme_view_model.dart';
import '../core/theme/app_colors.dart';

class SegmentedControl extends StatelessWidget {
  final String selectedMetric;
  final Function(String) onMetricChanged;

  const SegmentedControl({
    super.key,
    required this.selectedMetric,
    required this.onMetricChanged,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = ['Sıcaklık', 'Nem', 'Hava Gaz Kalitesi', 'Işık Akısı'];
    
    return Consumer<ThemeViewModel>(
      builder: (context, themeViewModel, child) {
        return Container(
          height: 40,
          decoration: BoxDecoration(
            color: themeViewModel.isDarkMode 
                ? AppColors.grey800 
                : AppColors.grey100,
            borderRadius: BorderRadius.circular(20),
          ),
      child: Row(
        children: metrics.map((metric) {
          final isSelected = selectedMetric == metric;
          return Expanded(
            child: GestureDetector(
              onTap: () => onMetricChanged(metric),
              child: Container(
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: isSelected 
                      ? (themeViewModel.isDarkMode ? AppColors.grey700 : Colors.white)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: isSelected ? [
                    BoxShadow(
                      color: themeViewModel.isDarkMode
                          ? Colors.black.withValues(alpha: 0.3)
                          : Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ] : null,
                ),
                child: Center(
                  child: Text(
                    metric,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected 
                          ? (themeViewModel.isDarkMode ? AppColors.primaryLight : AppColors.primary)
                          : (themeViewModel.isDarkMode ? AppColors.grey400 : AppColors.grey600),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
          ),
        );
      },
    );
  }
}
