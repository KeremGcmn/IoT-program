import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../viewmodels/theme_view_model.dart';

Widget buildDeviceSelector({
  required ThemeViewModel themeViewModel,
  required bool isLoadingDevices,
  required List<String> availableDevices,
  required String? selectedDeviceId,
  required Map<String, String> deviceNames,
  required Function(String?) onDeviceChanged,
}) {
  final isDarkMode = themeViewModel.isDarkMode;
  final textColor = isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface;
  final subTextColor = isDarkMode ? AppColors.grey400 : AppColors.grey600;

  if (isLoadingDevices) {
    return Row(
      children: [
        const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 12),
        Text(
          'Cihazlar yükleniyor...',
          style: TextStyle(fontSize: 14, color: subTextColor),
        ),
      ],
    );
  }

  if (availableDevices.isEmpty) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.orange.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.orange.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Henüz kayıtlı cihazınız yok',
              style: TextStyle(fontSize: 14, color: textColor),
            ),
          ),
        ],
      ),
    );
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Icon(Icons.devices, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            'Cihaz Seçin',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: subTextColor,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: isDarkMode ? AppColors.grey700.withValues(alpha: 0.3) : AppColors.grey100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDarkMode ? AppColors.grey600 : AppColors.grey300,
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selectedDeviceId,
            isExpanded: true,
            dropdownColor: isDarkMode ? AppColors.darkSurface : AppColors.white,
            selectedItemBuilder: (BuildContext context) {
              return availableDevices.map((deviceId) {
                final deviceName = deviceNames[deviceId] ?? deviceId;
                return Row(
                  children: [
                    Icon(
                      Icons.router,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        deviceName,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                );
              }).toList();
            },
            icon: Icon(
              Icons.arrow_drop_down,
              color: textColor,
            ),
            items: availableDevices.map((deviceId) {
              final deviceName = deviceNames[deviceId] ?? deviceId;
              final isSelected = selectedDeviceId == deviceId;
              
              return DropdownMenuItem<String>(
                value: deviceId,
                child: Row(
                  children: [
                    Icon(
                      Icons.router,
                      size: 18,
                      color: isSelected ? AppColors.primary : subTextColor,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            deviceName,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? AppColors.primary : textColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (deviceName != deviceId)
                            Text(
                              'ID: $deviceId',
                              style: TextStyle(
                                fontSize: 11,
                                color: subTextColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: onDeviceChanged,
          ),
        ),
      ),
    ],
  );
}
