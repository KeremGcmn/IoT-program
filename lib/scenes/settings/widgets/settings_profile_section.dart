import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme/app_colors.dart';
import '../../../viewmodels/theme_view_model.dart';
import '../models/room_settings.dart';
import 'settings_device_selector.dart';
import 'settings_threshold_item.dart';
import 'settings_room_chips.dart';

class SettingsProfileSection extends StatelessWidget {
  final ThemeViewModel themeViewModel;
  final String? selectedDeviceId;
  final List<String> availableDevices;
  final bool isLoadingDevices;
  final Map<String, String> deviceNames;
  final Function(String?) onDeviceChanged;
  final double tempThreshold;
  final double humThreshold;
  final double gasThreshold;
  final double ldrThreshold;
  final RoomType? selectedRoomType;
  final Function(RoomType?, bool) onRoomTypeSelected;
  final Function(String, double, String, String, int?, ThemeViewModel) onShowSliderDialog;
  final Function(String, ThemeViewModel) onShowRecommendationInfo;

  const SettingsProfileSection({
    super.key,
    required this.themeViewModel,
    required this.selectedDeviceId,
    required this.availableDevices,
    required this.isLoadingDevices,
    required this.deviceNames,
    required this.onDeviceChanged,
    required this.tempThreshold,
    required this.humThreshold,
    required this.gasThreshold,
    required this.ldrThreshold,
    required this.selectedRoomType,
    required this.onRoomTypeSelected,
    required this.onShowSliderDialog,
    required this.onShowRecommendationInfo,
  });

  // Firestore dokümanından olası isim alanlarını seç (proje içinde değişmiş olabilir)
  String _pickNameFromMap(Map<String, dynamic>? data) {
    if (data == null) return '';
    const keys = ['name', 'fullName', 'username', 'displayName'];
    for (final k in keys) {
      final v = data[k];
      final s = (v ?? '').toString().trim();
      if (s.isNotEmpty) return s;
    }
    return '';
  }

  // İstersen Auth displayName'i Firestore name ile senkronla (sessiz, UI bozmaz)
  Future<void> _syncAuthDisplayNameIfNeeded(String name) async {
    try {
      final u = FirebaseAuth.instance.currentUser;
      if (u == null) return;

      final current = (u.displayName ?? '').trim();
      final target = name.trim();
      if (target.isEmpty) return;

      if (current.isEmpty || current != target) {
        await u.updateDisplayName(target);
        await u.reload();
      }
    } catch (_) {
      // Sessiz geç
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = themeViewModel.isDarkMode;
    final textColor = isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface;
    final subTextColor = isDarkMode ? AppColors.grey400 : AppColors.grey600;

    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid;
    final email = user?.email ?? '';
    final authName = (user?.displayName ?? '').trim();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: isDarkMode ? Colors.black.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profil Başlığı
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                child: Icon(Icons.person, size: 32, color: AppColors.primary),
              ),
              const SizedBox(width: 16),

              Expanded(
                child: uid == null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Misafir',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                          const SizedBox(height: 4),
                          Text('Giriş yapılmadı', style: TextStyle(fontSize: 12, color: subTextColor)),
                        ],
                      )
                    : FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                        future: FirebaseFirestore.instance.collection('users').doc(uid).get(),
                        builder: (context, snapshot) {
                          // 🔥 Waiting durumunda "Yükleniyor…" basma → direkt fallback göster
                          final fallbackTitle = authName.isNotEmpty
                              ? authName
                              : (email.isNotEmpty ? email : 'Kullanıcı');

                          if (snapshot.hasError) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(fallbackTitle,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                                const SizedBox(height: 4),
                                Text(email.isNotEmpty ? email : ' ',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 12, color: subTextColor)),
                              ],
                            );
                          }

                          // waiting / none => fallback göster
                          if (!snapshot.hasData) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(fallbackTitle,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                                const SizedBox(height: 4),
                                Text(email.isNotEmpty ? email : ' ',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 12, color: subTextColor)),
                              ],
                            );
                          }

                          final data = snapshot.data!.data();
                          final firestoreName = _pickNameFromMap(data);

                          final titleName = firestoreName.isNotEmpty ? firestoreName : fallbackTitle;

                          if (firestoreName.isNotEmpty) {
                            // ignore: unawaited_futures
                            _syncAuthDisplayNameIfNeeded(firestoreName);
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(titleName,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                              const SizedBox(height: 4),
                              Text(email.isNotEmpty ? email : ' ',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 12, color: subTextColor)),
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),

          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),

          // CİHAZ SEÇİCİ
          buildDeviceSelector(
            themeViewModel: themeViewModel,
            isLoadingDevices: isLoadingDevices,
            availableDevices: availableDevices,
            selectedDeviceId: selectedDeviceId,
            deviceNames: deviceNames,
            onDeviceChanged: onDeviceChanged,
          ),
          const SizedBox(height: 20),

          // Eğer cihaz varsa eşik değerlerini göster
          if (selectedDeviceId != null && availableDevices.isNotEmpty) ...[
            Text(
              'Bildirim Sınırları (Threshold)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 16),

            // Oda Tipi Chip Butonları
            buildRoomTypeChips(
              themeViewModel: themeViewModel,
              selectedRoomType: selectedRoomType,
              onRoomTypeSelected: onRoomTypeSelected,
            ),
            const SizedBox(height: 20),

            // --- DB VERİLERİ İLE EŞİK DEĞERLERİ ---

            // Sıcaklık
            buildThresholdItem(
              themeViewModel: themeViewModel,
              icon: Icons.thermostat,
              label: 'Sıcaklık Alt Limiti',
              value: '${tempThreshold.toStringAsFixed(1)}°C',
              onTap: () => onShowSliderDialog(
                'Sıcaklık Limiti',
                tempThreshold,
                'temperature_thereshold',
                '°C',
                500,
                themeViewModel,
              ),
              onInfoTap: () => onShowRecommendationInfo('temp', themeViewModel),
            ),

            // Nem
            buildThresholdItem(
              themeViewModel: themeViewModel,
              icon: Icons.water_drop,
              label: 'Nem Alt Limiti',
              value: '%${humThreshold.round()}',
              onTap: () => onShowSliderDialog(
                'Nem Limiti',
                humThreshold,
                'humidity_thereshold',
                '%',
                null,
                themeViewModel,
              ),
              onInfoTap: () => onShowRecommendationInfo('humidity', themeViewModel),
            ),

            // MQ135 Gaz
            buildThresholdItem(
              themeViewModel: themeViewModel,
              icon: Icons.air,
              label: 'MQ135 Gaz Limiti',
              value: '${gasThreshold.round()} ppm',
              onTap: () => onShowSliderDialog(
                'Gaz (Hava Kalitesi) Limiti',
                gasThreshold,
                'mq135_thereshold',
                ' ppm',
                200,
                themeViewModel,
              ),
              onInfoTap: () => onShowRecommendationInfo('gas', themeViewModel),
            ),

            // LDR Işık
            buildThresholdItem(
              themeViewModel: themeViewModel,
              icon: Icons.lightbulb_outline,
              label: 'Işık (LDR) Limiti',
              value: '${ldrThreshold.round()}',
              onTap: () => onShowSliderDialog(
                'Işık Limiti',
                ldrThreshold,
                'ldr_thereshold',
                '',
                100,
                themeViewModel,
              ),
              onInfoTap: () => onShowRecommendationInfo('light', themeViewModel),
            ),
          ],
        ],
      ),
    );
  }
}
