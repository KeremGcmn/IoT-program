import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; // Tarih formatı için gerekli
import '../../viewmodels/weather_view_model.dart';
import '../../viewmodels/theme_view_model.dart';
import '../../core/theme/app_colors.dart';
import 'widgets/weather_notification_widgets.dart';
import 'widgets/weather_device_widgets.dart';
import 'widgets/weather_info_widgets.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  // --- KULLANICI & CİHAZ STATE'LERİ ---
  String? _mockUserId; // Firebase Auth'dan gelecek dinamik user ID
  String? _selectedDeviceId;
  List<String> _availableDevices = [];
  Map<String, String> _deviceNames = {}; // Cihaz ID -> Cihaz Adı mapping

  // --- SENSÖR VERİ STATE'LERİ ---
  Timer? _pollingTimer;
  String _humidity = "Veri Yükleniyor";
  String _temperature = "Veri Yükleniyor";
  String _airGas = "Veri Yükleniyor";
  String _lightPower = "Veri Yükleniyor";

  // --- BİLDİRİM STATE'İ ---
  List<Map<String, dynamic>> _notifications = [];
  StreamSubscription<DatabaseEvent>? _notificationsSubscription; // Dinleyiciyi yönetmek için

  bool _isDeviceListLoading = true;
  String? _deviceListError;


  @override
  void initState() {
    super.initState();
    _initializeFirebaseRTDB();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _notificationsSubscription?.cancel(); // Sayfa kapanırken dinlemeyi durdur
    super.dispose();
  }

  Future<void> _initializeFirebaseRTDB() async {
    try {
      await Firebase.initializeApp();
      print(">>> [INIT] Firebase initialized successfully.");

      // Firebase Auth kontrolü - Kullanıcı giriş yapmış mı?
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print(">>> [AUTH ERROR] Kullanıcı giriş yapmamış. Firebase Auth session'ı yok.");
        if (mounted) {
          setState(() {
            _isDeviceListLoading = false;
            _deviceListError = "Oturum açılmamış. Lütfen giriş yapın.";
            _mockUserId = null;
          });
        }
        return;
      }

      // Auth başarılı, session'daki user ID'yi al
      final userId = user.uid;
      print(">>> [AUTH SUCCESS] Kullanıcı ID'si alındı: $userId");

      if (mounted) {
        setState(() {
          _mockUserId = userId;
          _isDeviceListLoading = true;
          _deviceListError = null;
        });
      }
      
      try {
        final snapshot = await FirebaseDatabase.instance.ref("metrics/$_mockUserId").get();
      
        if (snapshot.exists && snapshot.value is Map) {
          final Map<dynamic, dynamic> devicesMap = snapshot.value as Map<dynamic, dynamic>;
          final deviceIds = devicesMap.keys.cast<String>().toList();
      
          // Cihaz isimlerini çek
          await _fetchDeviceNames(deviceIds);
      
          if (mounted) {
            setState(() {
              _availableDevices = deviceIds;
              _isDeviceListLoading = false;
            });
          }
      
          if (deviceIds.isNotEmpty) {
            _setSelectedDevice(deviceIds.first);
          }
      
        } else {
          if (mounted) {
            setState(() {
              _availableDevices = [];
              _isDeviceListLoading = false;
              _deviceListError = "Bu kullanıcıya ait cihaz bulunamadı.";
            });
          }
        }
      } catch (e) {
        print("Error fetching device list: $e");
        if (mounted) {
          setState(() {
            _isDeviceListLoading = false;
            _deviceListError = "Cihaz listesi yüklenemedi: $e";
          });
        }
      }

      // NOT: _listenToNotifications artık cihaz seçimi (_setSelectedDevice) içinde çağrılıyor.

      // Auth başarılı olduğu için polling timer'ı başlat
      _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
        if (_selectedDeviceId != null && _mockUserId != null) {
          _fetchLatestSensorData();
        }
      });

    } catch (e) {
      print(">>> [ERROR] Error initializing Firebase RTDB: $e");
      if (mounted) {
        setState(() {
          _deviceListError = "Firebase bağlantı hatası: $e";
          _isDeviceListLoading = false;
        });
      }
    }
  }

  // --- CİHAZ İSİMLERİNİ ÇEKME ---
  Future<void> _fetchDeviceNames(List<String> deviceIds) async {
    if (_mockUserId == null) return;
    
    Map<String, String> names = {};
    
    for (String deviceId in deviceIds) {
      try {
        final snapshot = await FirebaseDatabase.instance
            .ref("device_names/$_mockUserId/$deviceId")
            .get();
        
        if (snapshot.exists && snapshot.value is String) {
          names[deviceId] = snapshot.value as String;
        }
      } catch (e) {
        print(">>> [DEVICE NAME] Cihaz ismi çekme hatası ($deviceId): $e");
      }
    }
    
    if (mounted) {
      setState(() {
        _deviceNames = names;
      });
    }
  }

  // --- BİLDİRİMLERİ DİNLEME (REALTIME) ---
  void _listenToNotifications(String deviceId) {
    // Kullanıcı ID'si kontrolü
    if (_mockUserId == null) {
      print(">>> [NOTIF] HATA: Kullanıcı ID'si yok. Bildirimler dinlenemiyor.");
      return;
    }

    // Önceki dinlemeyi durdur (Cihaz değiştiyse çakışmasın)
    _notificationsSubscription?.cancel();

    final path = "user_notifications/$_mockUserId/$deviceId";
    print(">>> [NOTIF] Dinleme Başlatılıyor. Path: $path");

    DatabaseReference notificationsRef = FirebaseDatabase.instance.ref(path);

    // Bildirimleri dinle
    _notificationsSubscription = notificationsRef.onValue.listen((event) {
      if (event.snapshot.exists && event.snapshot.value is Map) {
        try {
          final Map<dynamic, dynamic> data = event.snapshot.value as Map<dynamic, dynamic>;
          
          List<Map<String, dynamic>> allNotifications = [];
          
          // İki farklı yapıyı kontrol et:
          // 1. Eğer direkt bildirim alanları varsa (is_read, notification_category, vb.)
          // 2. Eğer push ID'li yapı varsa (her key bir bildirim)
          
          bool isDirectStructure = data.containsKey('is_read') || 
                                   data.containsKey('notification_category') || 
                                   data.containsKey('notification_date');
          
          if (isDirectStructure) {
            // Yapı 1: Direkt bildirim alanları (tek bildirim)
            final Map<String, dynamic> notification = Map<String, dynamic>.from(data);
            notification['key'] = deviceId;
            
            // ZAMAN DAMGASINI FORMATLA
            if (notification['notification_date'] != null) {
              int? ts = int.tryParse(notification['notification_date'].toString());
              if (ts != null) {
                int millis = ts.toString().length > 10 ? ts : ts * 1000;
                final dt = DateTime.fromMillisecondsSinceEpoch(millis);
                notification['formatted_date'] = DateFormat('dd/MM HH:mm').format(dt);
              }
            }
            
            allNotifications.add(notification);
          } else {
            // Yapı 2: Push ID'li yapı (birden fazla bildirim)
            var entries = data.entries.toList();
            entries.sort((a, b) => b.key.toString().compareTo(a.key.toString()));
            
            for (var entry in entries) {
              if (entry.value is Map) {
                final Map<String, dynamic> notification = Map<String, dynamic>.from(entry.value as Map);
                notification['key'] = entry.key.toString();
                
                // ZAMAN DAMGASINI FORMATLA
                if (notification['notification_date'] != null) {
                  int? ts = int.tryParse(notification['notification_date'].toString());
                  if (ts != null) {
                    int millis = ts.toString().length > 10 ? ts : ts * 1000;
                    final dt = DateTime.fromMillisecondsSinceEpoch(millis);
                    notification['formatted_date'] = DateFormat('dd/MM HH:mm').format(dt);
                  }
                }
                
                allNotifications.add(notification);
              }
            }
          }

          // Sadece okunmamışları filtrele
          List<Map<String, dynamic>> filteredList = [];
          for (var notification in allNotifications) {
            if (notification['is_read'] == false) {
              filteredList.add(notification);
              // En fazla 3 tane göster
              if (filteredList.length >= 3) break;
            }
          }

          print(">>> [NOTIF] Filtrelenmiş Liste Boyutu: ${filteredList.length}");

          if (mounted) {
            setState(() {
              _notifications = filteredList;
            });
          }
        } catch (e) {
          print(">>> [NOTIF] HATA (İşleme): $e");
        }
      } else {
        if (mounted) setState(() => _notifications = []);
      }
    }, onError: (error) {
      print(">>> [NOTIF] Dinleme Hatası: $error");
    });
  }

  // --- BİLDİRİMİ OKUNDU OLARAK İŞARETLE ---
  Future<void> _markNotificationAsRead(String key) async {
    if (_selectedDeviceId == null || _mockUserId == null) return;
    try {
      // Path artık cihaz ID'sini de içeriyor
      final ref = FirebaseDatabase.instance.ref("user_notifications/$_mockUserId/$_selectedDeviceId/$key");
      await ref.update({'is_read': true});
      print(">>> [NOTIF] Bildirim okundu: $key");
      
      // State'i güncelle
      setState(() {
        _notifications.removeWhere((n) => n['key'] == key);
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bildirim okundu olarak işaretlendi'), duration: Duration(seconds: 1))
        );
      }
    } catch (e) {
      print(">>> [NOTIF] Güncelleme hatası: $e");
    }
  }

  // --- 2. CİHAZ SEÇİMİNİ YAPMA VE VERİ ÇEKİMİNİ TETİKLEME ---
  void _setSelectedDevice(String deviceId) {
    if (_selectedDeviceId == deviceId || _mockUserId == null) return;

    final weatherViewModel = Provider.of<WeatherViewModel>(context, listen: false);

    if (mounted) {
      setState(() {
        _selectedDeviceId = deviceId;
        _humidity = "Yükleniyor...";
        _temperature = "Yükleniyor...";
        _airGas = "Yükleniyor...";
        _lightPower = "Yükleniyor...";
      });
    }

    weatherViewModel.setSelectedDevice(_mockUserId!, deviceId);

    // Verileri çek
    _fetchLatestSensorData();

    // Bildirimleri dinle (Cihaz değiştiği için)
    _listenToNotifications(deviceId);
  }

  // --- 3. SEÇİLEN CİHAZA AİT SON VERİYİ ÇEKME ---
  Future<void> _fetchLatestSensorData() async {
    if (_selectedDeviceId == null || _mockUserId == null) return;

    try {
      final snapshot = await FirebaseDatabase.instance
          .ref("metrics/$_mockUserId/$_selectedDeviceId")
          .orderByChild('timestamp')
          .limitToLast(1)
          .get();

      if (snapshot.exists && snapshot.value is Map) {
        final Map<dynamic, dynamic> values = snapshot.value as Map<dynamic, dynamic>;
        final lastKey = values.keys.first;
        final firstChild = values[lastKey];

        final humidityValue = firstChild['humidity'];
        final temperatureValue = firstChild['temperature'];
        final airgasValue = firstChild['mq135'];
        final lightpowerValue = firstChild['ldr'];

        if (mounted) {
          setState(() {
            _humidity = humidityValue != null ? '$humidityValue%' : '--';
            _temperature = temperatureValue != null ? '$temperatureValue°C' : '--';
            _airGas = airgasValue != null ? '$airgasValue ppm' : '--';
            _lightPower = lightpowerValue != null ? '$lightpowerValue' : '--';
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _humidity = "Veri Yok";
            _temperature = "Veri Yok";
            _airGas = "Veri Yok";
            _lightPower = "Veri Yok";
          });
        }
      }
    } catch (e) {
      print("Error fetching sensor data: $e");
    }
  }

  // --- CİHAZ İSMİ GÜNCELLEME ---
  Future<void> _updateDeviceName(String deviceId, String deviceName) async {
    if (_mockUserId == null) return;

    try {
      final ref = FirebaseDatabase.instance.ref("device_names/$_mockUserId/$deviceId");
      if (deviceName.isNotEmpty) {
        await ref.set(deviceName);
        setState(() {
          _deviceNames[deviceId] = deviceName;
        });
      } else {
        await ref.remove();
        setState(() {
          _deviceNames.remove(deviceId);
        });
      }
      print(">>> [DEVICE NAME] Cihaz ismi güncellendi: $deviceId -> $deviceName");
    } catch (e) {
      print(">>> [DEVICE NAME] Cihaz ismi güncelleme hatası: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Cihaz ismi güncellenirken bir hata oluştu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeViewModel>(
      builder: (context, themeViewModel, child) {
        final isDarkMode = themeViewModel.isDarkMode;
        final onSurfaceColor = isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface;

        return Scaffold(
          backgroundColor: isDarkMode ? AppColors.darkBackground : AppColors.lightBackground,
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 160.0),
                child: Column(
                  children: [
                    // Cihaz Seçim Bölümü
                    _buildDeviceSelectionSection(isDarkMode),
                    const SizedBox(height: 24),
                    Consumer<WeatherViewModel>(
                      builder: (context, viewModel, child) {
                        if (_isDeviceListLoading || viewModel.isLoading) {
                          return const SizedBox(height: 300, child: Center(child: CircularProgressIndicator()));
                        }
                        if (_selectedDeviceId == null || _availableDevices.isEmpty) {
                          String message = _availableDevices.isEmpty
                              ? (_deviceListError ?? "Bağlı cihaz bulunamadı.")
                              : "Lütfen yukarıdan bir cihaz seçin.";
                          return buildInfoPlaceholder(onSurfaceColor, message);
                        }
                        if (viewModel.errorMessage.isNotEmpty) {
                          return buildErrorCard(viewModel, themeViewModel, () {
                            viewModel.clearError();
                            _fetchLatestSensorData();
                            viewModel.fetchWeatherData();
                          });
                        }

                        return Column(
                          children: [
                            const SizedBox(height: 24),
                            buildNotificationSection(
                              themeViewModel: themeViewModel,
                              notifications: _notifications,
                              onMarkAsRead: _markNotificationAsRead,
                            ),
                            const SizedBox(height: 24),
                            Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: buildInfoCard(context: context, label: 'Nem', value: _humidity, icon: Icons.water_drop, metricType: 'humidity', userId: _mockUserId ?? '', deviceId: _selectedDeviceId!, themeViewModel: themeViewModel)),
                                    const SizedBox(width: 12),
                                    Expanded(child: buildInfoCard(context: context, label: 'Sıcaklık', value: _temperature, icon: Icons.thermostat, metricType: 'temperature', userId: _mockUserId ?? '', deviceId: _selectedDeviceId!, themeViewModel: themeViewModel)),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(child: buildInfoCard(context: context, label: 'Hava Gaz Kalitesi', value: _airGas, icon: Icons.air, metricType: 'mq135', userId: _mockUserId ?? '', deviceId: _selectedDeviceId!, themeViewModel: themeViewModel)),
                                    const SizedBox(width: 12),
                                    Expanded(child: buildInfoCard(context: context, label: 'Işık Şiddeti', value: _lightPower, icon: Icons.lightbulb, metricType: 'ldr', userId: _mockUserId ?? '', deviceId: _selectedDeviceId!, themeViewModel: themeViewModel)),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            buildAirQualityGauge(
                              context: context,
                              themeViewModel: themeViewModel,
                              humidity: _humidity,
                              temperature: _temperature,
                              airGas: _airGas,
                              lightPower: _lightPower,
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDeviceSelectionSection(bool isDarkMode) {
    if (_isDeviceListLoading) return const Center(child: CircularProgressIndicator());
    if (_availableDevices.isEmpty) return Container();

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
            itemCount: _availableDevices.length,
            itemBuilder: (context, index) {
              final deviceId = _availableDevices[index];
              final isSelected = deviceId == _selectedDeviceId;
              final deviceName = _deviceNames[deviceId] ?? '';
              return GestureDetector(
                onTap: () => _setSelectedDevice(deviceId),
                child: buildDeviceCard(
                  deviceId: deviceId,
                  isSelected: isSelected,
                  isDarkMode: isDarkMode,
                  deviceName: deviceName,
                  onEditTap: () => showDeviceNameDialog(
                    context: context,
                    deviceId: deviceId,
                    currentName: deviceName.isNotEmpty ? deviceName : 'İsimsiz Cihaz',
                    isDarkMode: isDarkMode,
                    onSave: _updateDeviceName,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
