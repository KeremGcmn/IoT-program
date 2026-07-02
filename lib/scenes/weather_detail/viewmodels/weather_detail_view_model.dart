import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:intl/intl.dart';

class WeatherDetailViewModel extends ChangeNotifier {
  final String userId;
  final String deviceId;
  final DatabaseReference _dbRef;

  // --- SABİTLER ---
  static const int _secondsIn3Hours = 3 * 60 * 60;
  static const int _topChartGroupSize = 24;
  static const int _bottomChartGroupSize = 200;
  static const int _maxHistoryDays = 7;
  static const int _labelCount = 5; // İstenilen etiket sayısı

  // --- STATE DEĞİŞKENLERİ ---
  bool _isLoading = false;
  String? _errorMessage;

  // VERİTABANINDAKİ EN SON KAYDIN ZAMANI (Referans Noktası)
  int? _absoluteLatestTimestamp;

  // 1. GRAFİK: GÜNLÜK DETAY (3 Saatlik)
  List<double> _dailyPageData = [];
  List<int> _dailyPageTimestamps = [];
  int _dailyCurrentEndTimeCursor = 0; // Bu sayfanın bitiş zamanı
  int _dailyPageIndex = 0;

  // 2. GRAFİK: HAFTALIK ANALİZ
  List<double> _weeklyPageData = [];
  List<int> _weeklyPageTimestamps = [];
  int _dayOffset = 0;
  String _weeklyPageIdentifier = 'Yükleniyor...';

  // Max/Min Değerleri
  double _dailyRawMax = 0;
  double _dailyRawMin = 0;
  double _weeklyRawMax = 0;
  double _weeklyRawMin = 0;

  // --- GETTER'LAR ---
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<double> get dailyData => _dailyPageData;
  List<int> get dailyTimestamps => _dailyPageTimestamps;
  bool get isDailyLastPage => _dailyPageIndex == 0;
  int get dailyCurrentDisplayPage => _dailyPageIndex + 1;

  List<double> get weeklyData => _weeklyPageData;
  List<int> get weeklyTimestamps => _weeklyPageTimestamps;
  bool get isWeeklyLastPage => _dayOffset == 0;
  bool get isWeeklyFirstPage => _dayOffset >= _maxHistoryDays;
  String get weeklyPageTitle => _weeklyPageIdentifier;

  double get dailyTrueMax => _dailyRawMax;
  double get dailyTrueMin => _dailyRawMin;
  double get weeklyTrueMax => _weeklyRawMax;
  double get weeklyTrueMin => _weeklyRawMin;

  final String metricType;
  final String title;

  WeatherDetailViewModel({
    required this.metricType,
    required this.title,
    required this.userId,
    required this.deviceId,
  }) : _dbRef = FirebaseDatabase.instance.ref().child('metrics/$userId/$deviceId');

  // ---------------------------------------------------
  // VERİ ÇEKME BAŞLANGICI
  // ---------------------------------------------------
  Future<void> fetchData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // ÖNCE EN SON KAYDIN ZAMANINI BUL
      _absoluteLatestTimestamp = await _fetchLatestRecordTimestamp();

      int startPointForDaily;

      if (_absoluteLatestTimestamp != null) {
        startPointForDaily = _absoluteLatestTimestamp!;
        print('>>> [INIT] Referans Zamanı (Son Veri): ${_formatTime(startPointForDaily)}');
      } else {
        startPointForDaily = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        print('>>> [INIT] Veri yok, Referans Zamanı (Şimdi): ${_formatTime(startPointForDaily)}');
      }

      // 1. ÜST GRAFİK
      await _load3HourPage(targetEndTime: startPointForDaily);

      // 2. ALT GRAFİK: Bugün (Offset 0)
      await _loadHistoricalDayPage(dayOffset: 0);

    } catch (e) {
      _errorMessage = 'Veri çekme hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // En son kaydın timestamp'ini döndürür
  Future<int?> _fetchLatestRecordTimestamp() async {
    try {
      final snapshot = await _dbRef.orderByChild('timestamp').limitToLast(1).get();

      if (!snapshot.exists || snapshot.value == null) return null;

      final Map<dynamic, dynamic> values = snapshot.value as Map<dynamic, dynamic>;
      final Map<dynamic, dynamic> latestItem = values.values.first as Map<dynamic, dynamic>;

      return latestItem['timestamp'] as int?;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, List>> _fetchRawDataByTimeRange(int startTime, int endTime) async {
    final snapshot = await _dbRef
        .orderByChild('timestamp')
        .startAt(startTime.toDouble())
        .endAt(endTime.toDouble())
        .get();

    if (!snapshot.exists || snapshot.value == null) {
      return {'data': <double>[], 'timestamps': <int>[]};
    }

    final Map<dynamic, dynamic> values = snapshot.value as Map<dynamic, dynamic>;
    List<Map<dynamic, dynamic>> items = values.values
        .whereType<Map<dynamic, dynamic>>()
        .toList();

    items.sort((a, b) =>
        (a['timestamp'] as int? ?? 0).compareTo(b['timestamp'] as int? ?? 0));

    List<double> rawData = [];
    List<int> rawTimestamps = [];

    for (var item in items) {
      final metricValue = item[metricType];
      final timestampValue = item['timestamp'];
      if (timestampValue is int && metricValue != null) {
        double metric = (metricValue is int) ? metricValue.toDouble() : (metricValue as double);
        rawData.add(metric);
        rawTimestamps.add(timestampValue);
      }
    }
    return {'data': rawData, 'timestamps': rawTimestamps};
  }

  // ---------------------------------------------------
  // 1. GRAFİK MANTIĞI: Veriye Endeksli 3 Saatlik Pencere
  // ---------------------------------------------------
  Future<void> _load3HourPage({required int targetEndTime}) async {
    _isLoading = true;
    notifyListeners();

    _dailyCurrentEndTimeCursor = targetEndTime;
    int startTime = targetEndTime - _secondsIn3Hours;

    final rawDataMap = await _fetchRawDataByTimeRange(startTime, targetEndTime);
    final rawDataSlice = rawDataMap['data'] as List<double>;
    final rawTimestampSlice = rawDataMap['timestamps'] as List<int>;

    _setRawMinMax(rawDataSlice, true);

    if (rawDataSlice.isNotEmpty) {
      final groupedSlice = _groupRawData(rawDataSlice, rawTimestampSlice, _topChartGroupSize);
      _dailyPageData = groupedSlice['data'] as List<double>;
      _dailyPageTimestamps = groupedSlice['timestamps'] as List<int>;
    } else {
      _dailyPageData = [];
      _dailyPageTimestamps = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  void goToPreviousPage() {
    _dailyPageIndex++;
    int newEndTime = _dailyCurrentEndTimeCursor - _secondsIn3Hours;
    _load3HourPage(targetEndTime: newEndTime);
  }

  void goToNextPage() {
    if (_dailyPageIndex > 0) {
      _dailyPageIndex--;

      int limitTime = _absoluteLatestTimestamp ?? (DateTime.now().millisecondsSinceEpoch ~/ 1000);
      int newEndTime = _dailyCurrentEndTimeCursor + _secondsIn3Hours;

      if (newEndTime > limitTime || _dailyPageIndex == 0) {
        newEndTime = limitTime;
      }
      _load3HourPage(targetEndTime: newEndTime);
    }
  }

  // ---------------------------------------------------
  // 2. GRAFİK MANTIĞI: Haftalık Analiz
  // ---------------------------------------------------
  Future<void> _loadHistoricalDayPage({required int dayOffset}) async {
    _isLoading = true;
    notifyListeners();

    _dayOffset = dayOffset;
    DateTime now = DateTime.now();
    DateTime targetDate = now.subtract(Duration(days: dayOffset));

    DateTime startOfDay = DateTime(targetDate.year, targetDate.month, targetDate.day, 0, 0, 0);
    DateTime endOfDay = DateTime(targetDate.year, targetDate.month, targetDate.day, 23, 59, 59);

    int startTs = startOfDay.millisecondsSinceEpoch ~/ 1000;
    int endTs = endOfDay.millisecondsSinceEpoch ~/ 1000;

    final rawDataMap = await _fetchRawDataByTimeRange(startTs, endTs);
    final rawDataSlice = rawDataMap['data'] as List<double>;
    final rawTimestampSlice = rawDataMap['timestamps'] as List<int>;

    _setRawMinMax(rawDataSlice, false);

    if (rawDataSlice.isNotEmpty) {
      final groupedSlice = _groupRawData(rawDataSlice, rawTimestampSlice, _bottomChartGroupSize);
      _weeklyPageData = groupedSlice['data'] as List<double>;
      _weeklyPageTimestamps = groupedSlice['timestamps'] as List<int>;

      _weeklyPageIdentifier = DateFormat('d MMMM yyyy', 'tr_TR').format(targetDate);
    } else {
      _weeklyPageData = [];
      _weeklyPageTimestamps = [];
      String dateStr = DateFormat('d MMMM', 'tr_TR').format(targetDate);
      _weeklyPageIdentifier = '$dateStr (Veri Yok)';
    }

    _isLoading = false;
    notifyListeners();
  }

  void goToPreviousDay() {
    if (_dayOffset < _maxHistoryDays) {
      int newOffset = _dayOffset + 1;
      _loadHistoricalDayPage(dayOffset: newOffset);
    }
  }

  void goToNextDay() {
    if (_dayOffset > 0) {
      int newOffset = _dayOffset - 1;
      _loadHistoricalDayPage(dayOffset: newOffset);
    }
  }

  // --- YARDIMCI METOTLAR ---

  Map<String, List> _groupRawData(List<double> rawData, List<int> rawTimestamps, int groupSize) {
    if (rawData.isEmpty) return {'data': <double>[], 'timestamps': <int>[]};
    List<double> groupedData = [];
    List<int> groupedTimestamps = [];
    int total = rawData.length;
    for (int i = 0; i < total; i += groupSize) {
      int end = (i + groupSize < total) ? (i + groupSize) : total;
      final group = rawData.sublist(i, end);
      if (group.isEmpty) continue;
      final avg = group.reduce((a, b) => a + b) / group.length;
      groupedData.add(avg);
      int tsIndex = end - 1;
      groupedTimestamps.add(rawTimestamps[tsIndex]);
    }
    return {'data': groupedData, 'timestamps': groupedTimestamps};
  }

  void _setRawMinMax(List<double> rawDataSlice, bool isDaily) {
    if (rawDataSlice.isEmpty) {
      if (isDaily) { _dailyRawMax = _dailyRawMin = 0; } else { _weeklyRawMax = _weeklyRawMin = 0; }
      return;
    }
    final rawMax = rawDataSlice.reduce(max);
    final rawMin = rawDataSlice.reduce(min);
    if (isDaily) { _dailyRawMax = rawMax; _dailyRawMin = rawMin; } else { _weeklyRawMax = rawMax; _weeklyRawMin = rawMin; }
  }

  double _calculateAverage(List<double> data) => data.isEmpty ? 0 : data.reduce((a, b) => a + b) / data.length;
  double get dailyAverage => _calculateAverage(_dailyPageData);
  double get weeklyAverage => _calculateAverage(_weeklyPageData);

  String getUnit() {
    switch (metricType) {
      case 'humidity': return '%';
      case 'temperature': return '°C';
      case 'mq135': return 'ppm';
      case 'light': return 'lux';
      default: return '';
    }
  }

  String _formatTime(int timestamp) {
    final dt = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000).toLocal();
    return "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
  }

  /// Başlangıç ve bitiş zamanı arasında eşit dağıtılmış etiketler üretir.
  List<String> _generateDistributedLabels(int startTime, int endTime, int count) {
    List<String> labels = [];
    int totalDuration = endTime - startTime;
    if (totalDuration <= 0) return List.filled(count, _formatTime(startTime));

    double step = totalDuration / (count - 1);

    for (int i = 0; i < count; i++) {
      int currentTs = (startTime + (step * i)).round();
      labels.add(_formatTime(currentTs));
    }
    return labels;
  }

  // --- ETİKET MANTIĞI ---

  // 1. GRAFİK (Günlük - 3 Saatlik Pencere)
  List<String> get dailyLabels {
    int start;
    int end;

    if (_dailyPageTimestamps.isEmpty) {
      // Veri yoksa pencere sınırlarını kullan
      end = _dailyCurrentEndTimeCursor;
      start = end - _secondsIn3Hours;
    } else {
      // Veri varsa, listenin başındaki (en eski) ve sonundaki (en yeni) veriyi kullan
      // Böylece sadece veri olan aralık gösterilir.
      start = _dailyPageTimestamps.first;
      end = _dailyPageTimestamps.last;
    }

    return _generateDistributedLabels(start, end, _labelCount);
  }

  // 2. GRAFİK (Haftalık - Gün Bazlı Analiz)
  List<String> get weeklyLabels {
    if (_weeklyPageTimestamps.isEmpty) {
      return List.filled(_labelCount, '');
    }

    int start = _weeklyPageTimestamps.first;
    int end = _weeklyPageTimestamps.last;

    return _generateDistributedLabels(start, end, _labelCount);
  }
}
