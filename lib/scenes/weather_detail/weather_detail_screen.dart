import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../../core/theme/app_colors.dart';
import '../../viewmodels/theme_view_model.dart';
import 'viewmodels/weather_detail_view_model.dart';
import 'widgets/weather_detail_widgets.dart';

class WeatherDetailScreen extends StatefulWidget {
  final String title;
  final IconData icon;
  final String metricType;
  final String userId;
  final String deviceId;

  const WeatherDetailScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.metricType,
    required this.userId,
    required this.deviceId,
  });

  @override
  State<WeatherDetailScreen> createState() => _WeatherDetailScreenState();
}

class _WeatherDetailScreenState extends State<WeatherDetailScreen> {
  late WeatherDetailViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WeatherDetailViewModel(
      metricType: widget.metricType,
      title: widget.title,
      userId: widget.userId,
      deviceId: widget.deviceId,
    );
    _initializeLocaleAndData();
  }

  Future<void> _initializeLocaleAndData() async {
    try {
      await initializeDateFormatting('tr', null);
    } catch (e) {
      print('Locale initialization failed: $e');
    }
    _viewModel.fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<WeatherDetailViewModel>.value(
      value: _viewModel,
      child: Consumer<ThemeViewModel>(
        builder: (context, themeViewModel, child) {
          final unit = _viewModel.getUnit();
          return Scaffold(
            backgroundColor: themeViewModel.isDarkMode ? AppColors.darkBackground : AppColors.lightBackground,
            appBar: AppBar(
              backgroundColor: themeViewModel.isDarkMode ? AppColors.darkSurface : AppColors.lightSurface,
              elevation: 0,
              centerTitle: true,
              leading: IconButton(icon: Icon(Icons.arrow_back, color: themeViewModel.isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface), onPressed: () => Navigator.pop(context)),
              title: Row(mainAxisSize: MainAxisSize.min, children: [Icon(widget.icon, color: AppColors.primary, size: 24), const SizedBox(width: 8), Text(widget.title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: themeViewModel.isDarkMode ? AppColors.darkOnSurface : AppColors.lightOnSurface))]),
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                child: Consumer<WeatherDetailViewModel>(
                  builder: (context, viewModel, _) {
                    if (viewModel.isLoading) return const Center(child: Padding(padding: EdgeInsets.only(top: 80.0), child: CircularProgressIndicator()));
                    if (viewModel.errorMessage != null) return Center(child: Padding(padding: const EdgeInsets.only(top: 80.0), child: Text('Hata: ${viewModel.errorMessage!}')));

                    return Column(
                      children: [
                        buildChartCard(
                          cardTitle: 'Anlık Analiz (3 Saatlik Dilim)',
                          data: viewModel.dailyData,
                          labels: viewModel.dailyLabels,
                          average: viewModel.dailyAverage,
                          maxVal: viewModel.dailyTrueMax,
                          minVal: viewModel.dailyTrueMin,
                          unit: unit,
                          themeViewModel: themeViewModel,
                          viewModel: viewModel,
                          showDailyPagination: true,
                        ),

                        buildChartCard(
                          cardTitle: 'Haftalık Analiz',
                          data: viewModel.weeklyData,
                          labels: viewModel.weeklyLabels,
                          average: viewModel.weeklyAverage,
                          maxVal: viewModel.weeklyTrueMax,
                          minVal: viewModel.weeklyTrueMin,
                          unit: unit,
                          themeViewModel: themeViewModel,
                          viewModel: viewModel,
                          showWeeklyPagination: true,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
