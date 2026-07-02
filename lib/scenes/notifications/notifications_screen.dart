import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../viewmodels/theme_view_model.dart';
import '../../viewmodels/weather_view_model.dart'; // WeatherViewModel importu
import 'widgets/notification_card.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // --- DATABASE AYARLARI ---
  final String _mockUserId = 'xAKYYNxBClQVC7CGpUSWkxnEhqq1';
  String? _deviceId;

  // --- STATE DEĞİŞKENLERİ ---
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> _notifications = [];

  bool _isLoading = false; // İlk yükleme
  bool _isLoadingMore = false; // Sayfalama yüklemesi
  bool _hasMore = true; // Daha fazla veri var mı?

  bool _hideRead = false; // Okunanları gizle filtresi

  @override
  void initState() {
    super.initState();

    // Scroll dinleyicisi (Listenin sonuna gelince tetiklenir)
    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
        _loadMoreNotifications();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // WeatherViewModel'den seçili cihaz ID'sini al
    final weatherViewModel = Provider.of<WeatherViewModel>(context);
    final currentSelectedDeviceId = weatherViewModel.selectedDeviceId;

    // Eğer cihaz ID değiştiyse veya henüz set edilmediyse güncelle ve verileri çek
    if (currentSelectedDeviceId != null && currentSelectedDeviceId != _deviceId) {
      print(">>> [NOTIF SCREEN] Cihaz Değişti: $currentSelectedDeviceId");
      _deviceId = currentSelectedDeviceId;
      // Yeni cihaz için bildirimleri baştan yükle
      _fetchNotifications(isInitial: true);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // --- BİLDİRİMLERİ ÇEKME (SAYFALAMALI & YENİLEMELİ) ---
  Future<void> _fetchNotifications({bool isInitial = false}) async {
    if (_deviceId == null) return;

    // Pagination sırasında bitmişse veya zaten yükleniyorsa dur
    if (!isInitial) {
      if (!_hasMore || _isLoadingMore) return;
    }

    setState(() {
      if (isInitial) {
        _isLoading = true;
        // Yenileme durumunda listeyi ve imleçleri sıfırla
        _notifications.clear();
        _hasMore = true;
      } else {
        _isLoadingMore = true;
      }
    });

    try {
      // Dinamik cihaz ID'si kullanılıyor (_deviceId)
      final snapshot = await FirebaseDatabase.instance
          .ref("user_notifications/$_mockUserId/$_deviceId")
          .get();

      if (snapshot.exists && snapshot.value is Map) {
        final Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;
        
        List<Map<String, dynamic>> newItems = [];
        
        // İki farklı yapıyı kontrol et:
        // 1. Eğer direkt bildirim alanları varsa (is_read, notification_category, vb.)
        // 2. Eğer push ID'li yapı varsa (her key bir bildirim)
        
        bool isDirectStructure = data.containsKey('is_read') || 
                                 data.containsKey('notification_category') || 
                                 data.containsKey('notification_date');
        
        if (isDirectStructure) {
          // Yapı 1: Direkt bildirim alanları (tek bildirim)
          final Map<String, dynamic> notification = Map<String, dynamic>.from(data);
          notification['key'] = _deviceId ?? 'unknown';
          
          // Tarih formatlama
          if (notification['notification_date'] != null) {
            int? ts = int.tryParse(notification['notification_date'].toString());
            if (ts != null) {
              int millis = ts.toString().length > 10 ? ts : ts * 1000;
              final dt = DateTime.fromMillisecondsSinceEpoch(millis);
              notification['formatted_date'] = DateFormat('dd/MM/yyyy HH:mm').format(dt);
            }
          }
          
          newItems.add(notification);
        } else {
          // Yapı 2: Push ID'li yapı (birden fazla bildirim)
          data.forEach((key, value) {
            if (value is Map) {
              final Map<String, dynamic> notification = Map<String, dynamic>.from(value);
              notification['key'] = key.toString();
              
              // Tarih formatlama
              if (notification['notification_date'] != null) {
                int? ts = int.tryParse(notification['notification_date'].toString());
                if (ts != null) {
                  int millis = ts.toString().length > 10 ? ts : ts * 1000;
                  final dt = DateTime.fromMillisecondsSinceEpoch(millis);
                  notification['formatted_date'] = DateFormat('dd/MM/yyyy HH:mm').format(dt);
                }
              }
              
              newItems.add(notification);
            }
          });
          
          // Key'e göre sırala (Eskiden yeniye gelir)
          newItems.sort((a, b) => a['key'].compareTo(b['key']));
          // Listeyi ters çevir (Arayüzde en yeni en üstte olsun)
          newItems = newItems.reversed.toList();
        }

        setState(() {
          if (isInitial) {
            _notifications = newItems;
          } else {
            _notifications.addAll(newItems);
          }
          
          // Pagination kontrolü
          if (isDirectStructure || newItems.length < 20) {
            _hasMore = false;
          }
        });
      } else {
        // Veri yoksa
        setState(() {
          if (isInitial) {
            _notifications = [];
          }
          _hasMore = false;
        });
      }
    } catch (e) {
      print("Bildirim çekme hatası: $e");
    } finally {
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  // Daha fazla yükle
  Future<void> _loadMoreNotifications() async {
    await _fetchNotifications(isInitial: false);
  }

  // Yenile (Pull to Refresh)
  Future<void> _onRefresh() async {
    await _fetchNotifications(isInitial: true);
  }

  // Okunmamışları filtrele
  List<Map<String, dynamic>> get _filteredNotifications {
    if (_hideRead) {
      return _notifications.where((n) => n['is_read'] == false).toList();
    }
    return _notifications;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeViewModel>(
      builder: (context, themeViewModel, child) {
        final isDarkMode = themeViewModel.isDarkMode;
        final bgColor = isDarkMode ? AppColors.darkBackground : AppColors.lightBackground;
        final textColor = isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface;

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            title: Text(
              'Bildirim Geçmişi',
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
            ),
            backgroundColor: isDarkMode ? AppColors.darkSurface : AppColors.white,
            elevation: 0,
            centerTitle: true,
            iconTheme: IconThemeData(color: textColor),
            actions: [
              // FİLTRE BUTONU
              PopupMenuButton<bool>(
                icon: Icon(Icons.filter_list, color: textColor),
                onSelected: (value) {
                  setState(() {
                    _hideRead = value;
                  });
                },
                itemBuilder: (context) => [
                  CheckedPopupMenuItem(
                    checked: _hideRead,
                    value: true,
                    child: const Text("Okunanları Gizle"),
                  ),
                  CheckedPopupMenuItem(
                    checked: !_hideRead,
                    value: false,
                    child: const Text("Tümünü Göster"),
                  ),
                ],
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _onRefresh,
            color: AppColors.primary,
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredNotifications.isEmpty
                ? LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Container(
                  height: constraints.maxHeight,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.notifications_off_outlined, size: 64, color: isDarkMode ? Colors.grey[600] : Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        _hideRead ? 'Okunmamış bildiriminiz yok.' : 'Henüz bildirim yok.',
                        style: TextStyle(fontSize: 16, color: isDarkMode ? Colors.grey[500] : Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
            )
                : ListView.separated(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              // Navbar altında kalmaması için padding artırıldı
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              itemCount: _filteredNotifications.length + (_hasMore ? 1 : 0),
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == _filteredNotifications.length) {
                  return const Center(child: Padding(padding: EdgeInsets.all(10), child: CircularProgressIndicator()));
                }
                final item = _filteredNotifications[index];
                return buildNotificationCardFromData(themeViewModel, item);
              },
            ),
          ),
        );
      },
    );
  }
}
