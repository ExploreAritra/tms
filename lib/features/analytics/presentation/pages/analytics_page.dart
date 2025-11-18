import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/widgets/loading_widget.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../domain/entities/analytics.dart';
import '../controllers/analytics_controller.dart';
import '../widgets/cycle_time_widget.dart';
import '../widgets/shot_count_widget.dart';
import '../widgets/temperature_chart.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> with SingleTickerProviderStateMixin {
  final _analyticsController = Get.find<AnalyticsController>();
  final _deviceController = Get.find<DeviceController>();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadAnalytics();
  }

  void _loadAnalytics() {
    if (_deviceController.selectedDevice.value != null) {
      _analyticsController.loadAnalytics(
        _deviceController.selectedDevice.value!.deviceId,
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: _showDateRangePicker,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAnalytics,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Temperature'),
            Tab(text: 'Shot Count'),
            Tab(text: 'Performance'),
          ],
        ),
      ),
      body: Obx(
        () {
          if (_analyticsController.isLoading.value) {
            return const LoadingWidget(message: 'Loading analytics...');
          }

          final analytics = _analyticsController.currentAnalytics.value;

          if (analytics == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.analytics_outlined,
                    size: 64,
                    color: AppColors.textHint,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No analytics data available',
                    style: AppTextStyles.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _loadAnalytics,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildOverviewTab(analytics),
              _buildTemperatureTab(analytics),
              _buildShotCountTab(analytics),
              _buildPerformanceTab(analytics),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOverviewTab(Analytics analytics) {
    return RefreshIndicator(
      onRefresh: () async => _loadAnalytics(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Cards
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    'Temperature',
                    '${analytics.temperature?.toStringAsFixed(1) ?? 'N/A'}°C',
                    Icons.thermostat,
                    AppColors.chartTemperature,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    'Shot Count',
                    '${analytics.shotCount ?? 'N/A'}',
                    Icons.countertops,
                    AppColors.chartShotCount,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    'Cycle Time',
                    '${analytics.cycleTime?.toStringAsFixed(2) ?? 'N/A'}s',
                    Icons.timer,
                    AppColors.chartCycleTime,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    'Vibration',
                    '${analytics.vibration?.toStringAsFixed(2) ?? 'N/A'}Hz',
                    Icons.vibration,
                    AppColors.chartVibration,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Temperature Chart Preview
            Text(
              'Temperature Trend',
              style: AppTextStyles.h5,
            ),
            const SizedBox(height: 12),
            if (analytics.temperatureHistory != null && analytics.temperatureHistory!.isNotEmpty)
              SizedBox(
                height: 200,
                child: TemperatureChart(
                  data: analytics.temperatureHistory!,
                ),
              )
            else
              _buildNoDataCard('No temperature data available'),
            const SizedBox(height: 24),
            // Shot Count Preview
            Text(
              'Production Activity',
              style: AppTextStyles.h5,
            ),
            const SizedBox(height: 12),
            if (analytics.shotCountHistory != null && analytics.shotCountHistory!.isNotEmpty)
              ShotCountWidget(
                data: analytics.shotCountHistory!,
              )
            else
              _buildNoDataCard('No shot count data available'),
          ],
        ),
      ),
    );
  }

  Widget _buildTemperatureTab(Analytics analytics) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Current Temperature
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.chartTemperature.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.thermostat,
                      size: 40,
                      color: AppColors.chartTemperature,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Temperature',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${analytics.temperature?.toStringAsFixed(1) ?? 'N/A'}°C',
                          style: AppTextStyles.h2.copyWith(
                            color: AppColors.chartTemperature,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Temperature Chart
          Text(
            'Temperature History',
            style: AppTextStyles.h5,
          ),
          const SizedBox(height: 12),
          if (analytics.temperatureHistory != null && analytics.temperatureHistory!.isNotEmpty)
            SizedBox(
              height: 300,
              child: TemperatureChart(
                data: analytics.temperatureHistory!,
              ),
            )
          else
            _buildNoDataCard('No temperature history available'),
          const SizedBox(height: 24),
          // Temperature Stats
          Text(
            'Statistics',
            style: AppTextStyles.h5,
          ),
          const SizedBox(height: 12),
          _buildStatsCard(analytics.temperatureHistory),
        ],
      ),
    );
  }

  Widget _buildShotCountTab(Analytics analytics) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Total Shot Count
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.chartShotCount.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.countertops,
                      size: 40,
                      color: AppColors.chartShotCount,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Shot Count',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${analytics.shotCount ?? 'N/A'}',
                          style: AppTextStyles.h2.copyWith(
                            color: AppColors.chartShotCount,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Shot Count Chart
          Text(
            'Production Activity',
            style: AppTextStyles.h5,
          ),
          const SizedBox(height: 12),
          if (analytics.shotCountHistory != null && analytics.shotCountHistory!.isNotEmpty)
            ShotCountWidget(
              data: analytics.shotCountHistory!,
            )
          else
            _buildNoDataCard('No shot count history available'),
        ],
      ),
    );
  }

  Widget _buildPerformanceTab(Analytics analytics) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cycle Time
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.chartCycleTime.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.timer,
                          size: 40,
                          color: AppColors.chartCycleTime,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Average Cycle Time',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${analytics.cycleTime?.toStringAsFixed(2) ?? 'N/A'} seconds',
                              style: AppTextStyles.h3.copyWith(
                                color: AppColors.chartCycleTime,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Vibration
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.chartVibration.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.vibration,
                      size: 40,
                      color: AppColors.chartVibration,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Vibration Level',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${analytics.vibration?.toStringAsFixed(2) ?? 'N/A'} Hz',
                          style: AppTextStyles.h3.copyWith(
                            color: AppColors.chartVibration,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          CycleTimeWidget(cycleTime: analytics.cycleTime ?? 0),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppTextStyles.h4.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoDataCard(String message) {
    return Card(
      child: Container(
        height: 150,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.bar_chart,
              size: 48,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCard(List<TemperatureData>? data) {
    if (data == null || data.isEmpty) {
      return _buildNoDataCard('No statistics available');
    }

    final temps = data.map((e) => e.value).toList();
    final min = temps.reduce((a, b) => a < b ? a : b);
    final max = temps.reduce((a, b) => a > b ? a : b);
    final avg = temps.reduce((a, b) => a + b) / temps.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildStatRow('Minimum', '${min.toStringAsFixed(1)}°C'),
            const Divider(),
            _buildStatRow('Maximum', '${max.toStringAsFixed(1)}°C'),
            const Divider(),
            _buildStatRow('Average', '${avg.toStringAsFixed(1)}°C'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.bodyMedium,
          ),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  void _showDateRangePicker() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: _analyticsController.startDate.value,
        end: _analyticsController.endDate.value,
      ),
    );

    if (picked != null) {
      _analyticsController.updateDateRange(picked.start, picked.end);
      _loadAnalytics();
    }
  }
}
