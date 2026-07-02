import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../viewmodels/theme_view_model.dart';
import '../models/room_settings.dart';

Widget buildRoomTypeChips({
  required ThemeViewModel themeViewModel,
  required RoomType? selectedRoomType,
  required Function(RoomType?, bool) onRoomTypeSelected,
}) {
  final isDarkMode = themeViewModel.isDarkMode;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Oda Tipi Seçin',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: isDarkMode ? AppColors.grey400 : AppColors.grey600,
          letterSpacing: 0.5,
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 50,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: RoomType.values.map((roomType) {
              final isSelected = selectedRoomType == roomType;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: FilterChip(
                  avatar: Icon(
                    roomType.icon,
                    size: 18,
                    color: isSelected ? Colors.white : (isDarkMode ? AppColors.grey400 : AppColors.grey600),
                  ),
                  label: Text(roomType.label),
                  selected: isSelected,
                  onSelected: (selected) {
                    onRoomTypeSelected(selected ? roomType : null, selected);
                  },
                  selectedColor: AppColors.primary,
                  checkmarkColor: Colors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : (isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface),
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    fontSize: 13,
                  ),
                  backgroundColor: isDarkMode ? AppColors.grey700.withValues(alpha: 0.5) : AppColors.grey100,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : (isDarkMode ? AppColors.grey600 : AppColors.grey300),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    ],
  );
}
