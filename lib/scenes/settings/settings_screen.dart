// ignore_for_file: deprecated_member_use
import 'dart:async'; // StreamSubscription için gerekli
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/weather_view_model.dart';
import '../../viewmodels/theme_view_model.dart';
import '../../core/theme/app_colors.dart';
import '../login_screen.dart';

import 'models/room_settings.dart';
import 'widgets/settings_profile_section.dart';
import 'dialogs/settings_slider_dialog.dart';
import 'dialogs/settings_info_dialogs.dart';
import 'dialogs/settings_recommendation_dialog.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // --- AUTH / USER ---
  User? _user;

  // --- DATABASE REFERANSLARI ---
  DatabaseReference? _dbRef;
  StreamSubscription<DatabaseEvent>? _thresholdSubscription;

  // --- CİHAZ YÖNETİMİ ---
  List<String> _availableDevices = []; // Kullanıcının cihazları
  String? _selectedDeviceId; // Seçili cihaz ID'si
  bool _isLoadingDevices = true; // Cihazlar yükleniyor mu?
  Map<String, String> _deviceNames = {}; // Cihaz ID -> Cihaz Adı mapping

  // --- STATE DEĞİŞKENLERİ (Firebase'den dinamik olarak çekilecek) ---
  // Başlangıç değerleri fallback olarak kullanılır (Firebase'de veri yoksa)
  double _tempThreshold = 24.0;
  double _humThreshold = 50.0;
  double _gasThreshold = 600.0;
  double _ldrThreshold = 500.0;

  bool _isLoading = true; // Yükleniyor mu?
  RoomType? _selectedRoomType; // Seçili oda tipi

  @override
  void initState() {
    super.initState();

    _user = FirebaseAuth.instance.currentUser;

    // Eğer kullanıcı yoksa bu sayfa zaten anlamsız (ama crash olmasın)
    if (_user == null) {
      _isLoading = false;
      _isLoadingDevices = false;
      return;
    }

    // Önce kullanıcının cihazlarını çek
    _fetchAvailableDevices();
  }

  @override
  void dispose() {
    _thresholdSubscription?.cancel();
    super.dispose();
  }

  // --- 0. CİHAZ İSİMLERİNİ ÇEKME METODU ---
  Future<void> _fetchDeviceNames(List<String> deviceIds) async {
    if (_user == null) return;
    
    final uid = _user!.uid;
    Map<String, String> names = {};
    
    for (String deviceId in deviceIds) {
      try {
        final snapshot = await FirebaseDatabase.instance
            .ref("device_names/$uid/$deviceId")
            .get();
        
        if (snapshot.exists && snapshot.value is String) {
          names[deviceId] = snapshot.value as String;
        } else {
          // Eğer isim yoksa, ID'yi göster
          names[deviceId] = deviceId;
        }
      } catch (e) {
        print(">>> [DEVICE NAME] Cihaz ismi çekme hatası ($deviceId): $e");
        // Hata durumunda ID'yi kullan
        names[deviceId] = deviceId;
      }
    }
    
    if (mounted) {
      setState(() {
        _deviceNames = names;
      });
    }
  }

  // --- 1. CİHAZLARI ÇEKME METODU ---
  Future<void> _fetchAvailableDevices() async {
    if (_user == null) return;

    setState(() {
      _isLoadingDevices = true;
    });

    try {
      final uid = _user!.uid;
      final snapshot = await FirebaseDatabase.instance
          .ref('metrics/$uid')
          .get();

      if (snapshot.exists && snapshot.value is Map) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        final deviceIds = data.keys.map((key) => key.toString()).toList();

        // Cihaz isimlerini çek
        await _fetchDeviceNames(deviceIds);

        if (mounted) {
          // WeatherViewModel'den seçili cihazı kontrol et
          final weatherViewModel = Provider.of<WeatherViewModel>(context, listen: false);
          final currentSelectedDeviceId = weatherViewModel.selectedDeviceId;

          setState(() {
            _availableDevices = deviceIds;
            
            // Eğer WeatherViewModel'de seçili bir cihaz varsa ve listede varsa, onu seç
            // Yoksa ilk cihazı varsayılan olarak seç
            if (currentSelectedDeviceId != null && deviceIds.contains(currentSelectedDeviceId)) {
              _selectedDeviceId = currentSelectedDeviceId;
            } else if (deviceIds.isNotEmpty) {
              _selectedDeviceId = deviceIds.first;
              // İlk cihazı WeatherViewModel'e de bildir
              weatherViewModel.setSelectedDevice(uid, deviceIds.first);
            }

            // Seçilen cihaz için işlemleri başlat
            if (_selectedDeviceId != null) {
              // Seçilen cihaz için DB referansını oluştur
              _updateDatabaseReference();
              // İlk yükleme için verileri çek
              _fetchInitialThresholds();
              // Verileri anlık dinlemeye başla
              _listenToThresholds();
            }
            
            _isLoadingDevices = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _availableDevices = [];
            _isLoadingDevices = false;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print(">>> [ERROR] Cihazlar çekilirken hata: $e");
      if (mounted) {
        setState(() {
          _isLoadingDevices = false;
          _isLoading = false;
        });
      }
    }
  }

  // --- CİHAZ DEĞİŞTİRİLDİĞİNDE ÇAĞRILACAK METOD ---
  void _onDeviceChanged(String? newDeviceId) {
    if (newDeviceId == null || newDeviceId == _selectedDeviceId) return;

    setState(() {
      _selectedDeviceId = newDeviceId;
      _isLoading = true;
      // Oda tipi seçimini sıfırla (her cihaz için ayrı)
      _selectedRoomType = null;
    });

    // Eski dinleyiciyi iptal et
    _thresholdSubscription?.cancel();

    // Yeni cihaz için DB referansını güncelle
    _updateDatabaseReference();

    // Yeni cihazın threshold değerlerini çek
    _fetchInitialThresholds();

    // Yeni dinleyici başlat
    _listenToThresholds();

    // WeatherViewModel'e de bildir (bildirimler ekranı için)
    final weatherViewModel = Provider.of<WeatherViewModel>(context, listen: false);
    weatherViewModel.setSelectedDevice(_user!.uid, newDeviceId);
  }

  // --- DATABASE REFERANSINI GÜNCELLEME ---
  void _updateDatabaseReference() {
    if (_user == null || _selectedDeviceId == null) return;

    final uid = _user!.uid;
    _dbRef = FirebaseDatabase.instance.ref('user_theresholds/$uid/$_selectedDeviceId/metrics');
  }

  // --- 0. İLK VERİ ÇEKME METODU (One-time fetch) ---
  Future<void> _fetchInitialThresholds() async {
    if (_dbRef == null) return;

    try {
      final snapshot = await _dbRef!.get();
      
      if (snapshot.exists && snapshot.value is Map) {
        final data = snapshot.value as Map<dynamic, dynamic>;

        if (mounted) {
          setState(() {
            _tempThreshold = _parseToDouble(data['temperature_thereshold']) ?? 24.0;
            _humThreshold = _parseToDouble(data['humidity_thereshold']) ?? 50.0;
            _gasThreshold = _parseToDouble(data['mq135_thereshold']) ?? 600.0;
            _ldrThreshold = _parseToDouble(data['ldr_thereshold']) ?? 500.0;
            _isLoading = false;
          });
        }
      } else {
        // DB'de veri yoksa, varsayılan değerleri kullan (ama DB'ye yazma - kullanıcı bir değişiklik yaptığında yazılacak)
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print(">>> [ERROR] İlk threshold değerleri çekilirken hata: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // --- 1. VERİ DİNLEME METODU (REALTIME) ---
  void _listenToThresholds() {
    if (_dbRef == null) return;

    _thresholdSubscription = _dbRef!.onValue.listen((event) {
      if (event.snapshot.exists && event.snapshot.value is Map) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;

        if (mounted) {
          setState(() {
            // Firebase'den gelen değerleri kullan (mock değerler YOK)
            _tempThreshold = _parseToDouble(data['temperature_thereshold']) ?? _tempThreshold;
            _humThreshold = _parseToDouble(data['humidity_thereshold']) ?? _humThreshold;
            _gasThreshold = _parseToDouble(data['mq135_thereshold']) ?? _gasThreshold;
            _ldrThreshold = _parseToDouble(data['ldr_thereshold']) ?? _ldrThreshold;
            _isLoading = false;
          });
        }
      } else {
        // DB'de veri yoksa mevcut değerleri koru
        if (mounted) setState(() => _isLoading = false);
      }
    }, onError: (error) {
      print(">>> [ERROR] Threshold dinleme hatası: $error");
      if (mounted) setState(() => _isLoading = false);
    });
  }

  // --- 2. VERİ GÜNCELLEME METODU (Custom değer seçildiğinde) ---
  Future<void> _updateThreshold(String key, double value) async {
    if (_dbRef == null || _user == null || _selectedDeviceId == null) {
      print(">>> [ERROR] _updateThreshold: _dbRef, _user veya _selectedDeviceId null!");
      print(">>>   - _dbRef: $_dbRef");
      print(">>>   - _user: $_user");
      print(">>>   - _selectedDeviceId: $_selectedDeviceId");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Database bağlantısı yok veya cihaz seçilmedi.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final uid = _user!.uid;
    final path = 'user_theresholds/$uid/$_selectedDeviceId/metrics';
    print(">>> [UPDATE] Threshold güncelleniyor:");
    print(">>>   - Path: $path");
    print(">>>   - Device: $_selectedDeviceId");
    print(">>>   - Key: $key");
    print(">>>   - Value: $value");
    print(">>>   - _dbRef path: ${_dbRef!.path}");

    // Eski değerleri sakla (hata durumunda geri almak için)
    final oldTemp = _tempThreshold;
    final oldHum = _humThreshold;
    final oldGas = _gasThreshold;
    final oldLdr = _ldrThreshold;

    // Lokal state güncellemesi (Optimistik UI)
    setState(() {
      switch (key) {
        case 'temperature_thereshold':
          _tempThreshold = value;
          break;
        case 'humidity_thereshold':
          _humThreshold = value;
          break;
        case 'mq135_thereshold':
          _gasThreshold = value;
          break;
        case 'ldr_thereshold':
          _ldrThreshold = value;
          break;
      }
    });

    try {
      // Firebase Realtime Database'e yaz - user_theresholds/<user_id>/metrics/{key}: value
      // Önce mevcut değerleri çek, sonra update yap (path yoksa set ile oluştur)
      final currentSnapshot = await _dbRef!.get();
      
      if (currentSnapshot.exists) {
        // Path varsa, sadece ilgili key'i güncelle
        await _dbRef!.update({key: value});
        print(">>> [SUCCESS] Threshold güncellendi (update): $key = $value");
      } else {
        // Path yoksa, tüm değerleri set et (ilk yazma)
        await _dbRef!.set({
          'temperature_thereshold': key == 'temperature_thereshold' ? value : _tempThreshold,
          'humidity_thereshold': key == 'humidity_thereshold' ? value : _humThreshold,
          'mq135_thereshold': key == 'mq135_thereshold' ? value : _gasThreshold,
          'ldr_thereshold': key == 'ldr_thereshold' ? value : _ldrThreshold,
        });
        print(">>> [SUCCESS] Threshold oluşturuldu (set): $key = $value (ilk yazma)");
      }
      
      print(">>>   - Firebase path: $path");
      print(">>>   - Key: $key");
      print(">>>   - Value: $value");
    } catch (e, stackTrace) {
      print(">>> [ERROR] Threshold güncellenirken hata: $e");
      print(">>>   - Stack trace: $stackTrace");
      
      // Hata durumunda state'i eski değerlerine geri al
      if (mounted) {
        setState(() {
          _tempThreshold = oldTemp;
          _humThreshold = oldHum;
          _gasThreshold = oldGas;
          _ldrThreshold = oldLdr;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Kaydedilemedi: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
      
      // Firebase'den tekrar çek (güncel değerleri al)
      await _fetchInitialThresholds();
    }
  }

  // Yardımcı: Sayısal dönüşüm (int veya double gelebilir)
  double? _parseToDouble(dynamic value) {
    if (value == null) return null;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value);
    return null;
  }

  // --- ODA TİPİNE GÖRE DEĞERLERİ UYGULA (Bebek Odası, Mutfak, Yatak Odası seçildiğinde) ---
  Future<void> _applyRoomPreset(RoomType roomType) async {
    final preset = RoomPresets.presets[roomType];
    if (preset == null || _dbRef == null || _user == null || _selectedDeviceId == null) {
      print(">>> [ERROR] _applyRoomPreset: preset, _dbRef, _user veya _selectedDeviceId null!");
      return;
    }

    final uid = _user!.uid;
    final path = 'user_theresholds/$uid/$_selectedDeviceId/metrics';
    
    // Eski değerleri sakla (hata durumunda geri almak için)
    final oldTemp = _tempThreshold;
    final oldHum = _humThreshold;
    final oldGas = _gasThreshold;
    final oldLdr = _ldrThreshold;

    // Lokal state güncellemesi (Optimistik UI)
    setState(() {
      _tempThreshold = preset['temperature']!;
      _humThreshold = preset['humidity']!;
      _gasThreshold = preset['mq135']!;
      _ldrThreshold = preset['ldr']!;
    });

    try {
      // Firebase Realtime Database'e tüm değerleri yaz
      // Schema: user_theresholds/<user_id>/metrics/{temperature_thereshold, humidity_thereshold, mq135_thereshold, ldr_thereshold}
      
      // Önce mevcut değerleri kontrol et
      final currentSnapshot = await _dbRef!.get();
      
      final valuesToWrite = {
        'temperature_thereshold': preset['temperature']!,
        'humidity_thereshold': preset['humidity']!,
        'mq135_thereshold': preset['mq135']!,
        'ldr_thereshold': preset['ldr']!,
      };

      if (currentSnapshot.exists) {
        // Path varsa, update kullan
        await _dbRef!.update(valuesToWrite);
        print(">>> [SUCCESS] ${roomType.label} preset değerleri güncellendi (update)");
      } else {
        // Path yoksa, set kullan (ilk yazma)
        await _dbRef!.set(valuesToWrite);
        print(">>> [SUCCESS] ${roomType.label} preset değerleri oluşturuldu (set - ilk yazma)");
      }

      print(">>>   - Path: $path");
      print(">>>   - temperature_thereshold: ${preset['temperature']}");
      print(">>>   - humidity_thereshold: ${preset['humidity']}");
      print(">>>   - mq135_thereshold: ${preset['mq135']}");
      print(">>>   - ldr_thereshold: ${preset['ldr']}");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${roomType.label} için önerilen değerler uygulandı ve kaydedildi'),
            backgroundColor: AppColors.primary,
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e, stackTrace) {
      print(">>> [ERROR] Preset değerler uygulanırken hata: $e");
      print(">>>   - Stack trace: $stackTrace");
      
      // Hata durumunda state'i eski değerlerine geri al
      if (mounted) {
        setState(() {
          _tempThreshold = oldTemp;
          _humThreshold = oldHum;
          _gasThreshold = oldGas;
          _ldrThreshold = oldLdr;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Değerler uygulanırken hata oluştu: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
        
        // Firebase'den tekrar çek (güncel değerleri al)
        await _fetchInitialThresholds();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeViewModel>(
      builder: (context, themeViewModel, child) {
        return Scaffold(
          backgroundColor: themeViewModel.isDarkMode ? AppColors.darkBackground : AppColors.lightBackground,
          appBar: AppBar(
            title: const Text(
              'Ayarlar',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 20,
              ),
            ),
            backgroundColor: themeViewModel.isDarkMode ? AppColors.darkSurface : AppColors.lightSurface,
            elevation: 0,
            centerTitle: true,
          ),
          body: (_isLoadingDevices || _isLoading)
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 160),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- PROFİL VE EŞİK DEĞERLERİ ---
                      SettingsProfileSection(
                        themeViewModel: themeViewModel,
                        selectedDeviceId: _selectedDeviceId,
                        availableDevices: _availableDevices,
                        isLoadingDevices: _isLoadingDevices,
                        deviceNames: _deviceNames,
                        onDeviceChanged: _onDeviceChanged,
                        tempThreshold: _tempThreshold,
                        humThreshold: _humThreshold,
                        gasThreshold: _gasThreshold,
                        ldrThreshold: _ldrThreshold,
                        selectedRoomType: _selectedRoomType,
                        onRoomTypeSelected: (roomType, selected) {
                          setState(() {
                            if (selected) {
                              _selectedRoomType = roomType;
                              if (roomType != null) {
                                _applyRoomPreset(roomType);
                              }
                            } else {
                              _selectedRoomType = null;
                            }
                          });
                        },
                        onShowSliderDialog: (title, initialValue, dbKey, unit, divisions, themeVm) {
                          showSliderBottomSheet(
                            context: context,
                            title: title,
                            initialValue: initialValue,
                            min: dbKey == 'temperature_thereshold' ? 0 : (dbKey == 'humidity_thereshold' ? 0 : (dbKey == 'mq135_thereshold' ? 0 : 0)),
                            max: dbKey == 'temperature_thereshold' ? 50 : (dbKey == 'humidity_thereshold' ? 100 : (dbKey == 'mq135_thereshold' ? 2000 : 4095)),
                            unit: unit,
                            dbKey: dbKey,
                            themeViewModel: themeVm,
                            onSave: _updateThreshold,
                            divisions: divisions,
                          );
                        },
                        onShowRecommendationInfo: (metricType, themeVm) {
                          showRecommendationInfo(context, metricType, themeVm);
                        },
                      ),

                      const SizedBox(height: 20),

                      // Hava Durumu Ayarları
                      _buildSectionCard(
                        title: 'Hava Durumu',
                        themeViewModel: themeViewModel,
                        children: [
                          _buildSettingItem(
                            themeViewModel: themeViewModel,
                            icon: Icons.location_on,
                            title: 'Şehir',
                            subtitle: 'İstanbul',
                            onTap: () => showCityDialog(context),
                          ),
                          _buildSettingItem(
                            themeViewModel: themeViewModel,
                            icon: Icons.refresh,
                            title: 'Verileri Yenile',
                            subtitle: 'Hava durumu verilerini güncelle',
                            onTap: () => _refreshWeatherData(context),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Görünüm Ayarları
                      _buildSectionCard(
                        title: 'Görünüm',
                        themeViewModel: themeViewModel,
                        children: [
                          _buildSettingItem(
                            themeViewModel: themeViewModel,
                            icon: Icons.palette,
                            title: 'Tema',
                            subtitle: themeViewModel.currentThemeName,
                            onTap: () => showThemeDialog(context, themeViewModel),
                          ),
                          _buildSettingItem(
                            themeViewModel: themeViewModel,
                            icon: Icons.language,
                            title: 'Dil',
                            subtitle: 'Türkçe',
                            onTap: () => showLanguageDialog(context),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Uygulama Bilgileri
                      _buildSectionCard(
                        title: 'Uygulama',
                        themeViewModel: themeViewModel,
                        children: [
                          _buildSettingItem(
                            themeViewModel: themeViewModel,
                            icon: Icons.info_outline,
                            title: 'Hakkında',
                            subtitle: 'Versiyon 1.0.0',
                            onTap: () => showAppAboutDialog(context),
                          ),
                          _buildSettingItem(
                            themeViewModel: themeViewModel,
                            icon: Icons.help_outline,
                            title: 'Yardım',
                            subtitle: 'Sık sorulan sorular',
                            onTap: () => showHelpDialog(context),
                          ),
                          _buildSettingItem(
                            themeViewModel: themeViewModel,
                            icon: Icons.privacy_tip_outlined,
                            title: 'Gizlilik',
                            subtitle: 'Gizlilik politikası',
                            onTap: () => showPrivacyDialog(context),
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Çıkış Yap Butonu
                      _buildLogoutButton(themeViewModel),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildSectionCard({
    required String title,
    required ThemeViewModel themeViewModel,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: themeViewModel.isDarkMode ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: themeViewModel.isDarkMode ? Colors.black.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: themeViewModel.isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSettingItem({
    required ThemeViewModel themeViewModel,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: themeViewModel.isDarkMode
                    ? AppColors.primary.withValues(alpha: 0.2)
                    : AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: themeViewModel.isDarkMode ? AppColors.primaryLight : AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: themeViewModel.isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: themeViewModel.isDarkMode ? AppColors.grey400 : AppColors.grey600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: themeViewModel.isDarkMode ? AppColors.grey500 : AppColors.grey400,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _refreshWeatherData(BuildContext context) {
    final viewModel = Provider.of<WeatherViewModel>(context, listen: false);
    viewModel.fetchWeatherData();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Hava durumu verileri yenileniyor...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // --- ÇIKIŞ YAP BUTONU WIDGET'I ---
  Widget _buildLogoutButton(ThemeViewModel themeViewModel) {
    final isDarkMode = themeViewModel.isDarkMode;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDarkMode ? Colors.black.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: () => _handleLogout(themeViewModel),
        icon: const Icon(Icons.logout, size: 20),
        label: const Text(
          'Hesaptan Çıkış Yap',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red.withValues(alpha: 0.1),
          foregroundColor: Colors.red,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.red.withValues(alpha: 0.3), width: 1),
          ),
          elevation: 0,
        ),
      ),
    );
  }

  // --- ÇIKIŞ YAPMA FONKSİYONU ---
  Future<void> _handleLogout(ThemeViewModel themeViewModel) async {
    // Onay dialogu göster
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) {
        final isDarkMode = themeViewModel.isDarkMode;
        return AlertDialog(
          backgroundColor: isDarkMode ? AppColors.darkSurface : AppColors.lightSurface,
          title: Text(
            'Hesaptan Çıkış Yap',
            style: TextStyle(
              color: isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'Hesabınızdan çıkmak istediğinizden emin misiniz?',
            style: TextStyle(
              color: isDarkMode ? AppColors.grey400 : AppColors.grey600,
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'İptal',
                style: TextStyle(
                  color: isDarkMode ? AppColors.grey400 : AppColors.grey600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Çıkış Yap'),
            ),
          ],
        );
      },
    );

    // Kullanıcı iptal ettiyse çık
    if (shouldLogout != true) return;

    try {
      // Firebase Auth'dan çıkış yap
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      // Login ekranına yönlendir ve tüm navigasyon stack'ini temizle
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );

      // Başarı mesajı göster
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Başarıyla çıkış yapıldı'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      // Hata mesajı göster
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Çıkış yapılırken bir hata oluştu: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}
