import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../../core/theme/app_colors.dart';

Widget buildDeviceSelectionSection({
  required bool isDarkMode,
  required bool isDeviceListLoading,
  required List<String> availableDevices,
  required Function(String) onDeviceSelected,
}) {
  if (isDeviceListLoading) return const Center(child: CircularProgressIndicator());
  if (availableDevices.isEmpty) return Container();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Cihaz Seçimi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface)),
      const SizedBox(height: 12),
      SizedBox(
        height: 140,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          scrollDirection: Axis.horizontal,
          itemCount: availableDevices.length,
          itemBuilder: (context, index) {
            final deviceId = availableDevices[index];
            return GestureDetector(
              onTap: () => onDeviceSelected(deviceId),
              child: Container(
                width: 200,
                margin: const EdgeInsets.only(right: 12),
                child: buildDeviceCard(deviceId: deviceId, isSelected: false, isDarkMode: isDarkMode, deviceName: '', onEditTap: () {}),
              ),
            );
          },
        ),
      ),
    ],
  );
}

Widget buildDeviceCard({
  required String deviceId,
  required bool isSelected,
  required bool isDarkMode,
  required String deviceName,
  required VoidCallback onEditTap,
}) {
  final cardColor = isDarkMode
      ? (isSelected ? AppColors.primaryDark : AppColors.darkSurface)
      : (isSelected ? AppColors.primary.withValues(alpha: 0.9) : AppColors.white);
  final textColor = isSelected ? Colors.white : (isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface);
  final displayName = deviceName.isNotEmpty ? deviceName : 'İsimsiz Cihaz';

  return Container(
    width: 200,
    margin: const EdgeInsets.only(right: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: cardColor,
      borderRadius: BorderRadius.circular(16),
      border: isSelected ? Border.all(color: AppColors.primaryLight, width: 3) : null,
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isSelected ? 0.2 : 0.05), blurRadius: 8, offset: const Offset(0, 4))],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(Icons.device_hub, color: isSelected ? Colors.white : AppColors.primary, size: 24),
            GestureDetector(
              onTap: onEditTap,
              child: Icon(
                Icons.edit,
                color: textColor.withValues(alpha: 0.7),
                size: 18,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text('Cihaz ID:', style: TextStyle(fontSize: 10, color: textColor.withValues(alpha: 0.7)), overflow: TextOverflow.ellipsis),
        Text(deviceId, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: textColor), overflow: TextOverflow.ellipsis, maxLines: 1),
        const SizedBox(height: 4),
        Text('Cihaz Adı:', style: TextStyle(fontSize: 10, color: textColor.withValues(alpha: 0.7)), overflow: TextOverflow.ellipsis),
        Text(displayName, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textColor), overflow: TextOverflow.ellipsis, maxLines: 1),
      ],
    ),
  );
}

Future<void> showDeviceNameDialog({
  required BuildContext context,
  required String deviceId,
  required String currentName,
  required bool isDarkMode,
  required Function(String, String) onSave,
}) async {
  final TextEditingController nameController = TextEditingController(text: currentName == 'İsimsiz Cihaz' ? '' : currentName);
  final bgColor = isDarkMode ? AppColors.darkSurface : AppColors.white;
  final textColor = isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface;

  await showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        backgroundColor: bgColor,
        title: Text(
          'Cihaz Adı Düzenle',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: nameController,
          autofocus: true,
          style: TextStyle(color: textColor),
          decoration: InputDecoration(
            labelText: 'Cihaz Adı',
            labelStyle: TextStyle(color: textColor.withValues(alpha: 0.7)),
            hintText: 'Örn: Ofis Odası',
            hintStyle: TextStyle(color: textColor.withValues(alpha: 0.5)),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: textColor.withValues(alpha: 0.3)),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.primary, width: 2),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          maxLength: 50,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'İptal',
              style: TextStyle(color: textColor.withValues(alpha: 0.7)),
            ),
          ),
          TextButton(
            onPressed: () async {
              final newName = nameController.text.trim();
              await onSave(deviceId, newName);
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
            child: Text(
              'Kaydet',
              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      );
    },
  );
}

Future<void> updateDeviceName({
  required String? mockUserId,
  required String deviceId,
  required String deviceName,
  required Function(String, String) onUpdate,
}) async {
  if (mockUserId == null) return;

  try {
    final ref = FirebaseDatabase.instance.ref("device_names/$mockUserId/$deviceId");
    if (deviceName.isNotEmpty) {
      await ref.set(deviceName);
      onUpdate(deviceId, deviceName);
      print(">>> [DEVICE NAME] Cihaz ismi güncellendi: $deviceId -> $deviceName");
    } else {
      await ref.remove();
      onUpdate(deviceId, '');
      print(">>> [DEVICE NAME] Cihaz ismi silindi: $deviceId");
    }
  } catch (e) {
    print(">>> [DEVICE NAME] Cihaz ismi güncelleme hatası: $e");
  }
}
