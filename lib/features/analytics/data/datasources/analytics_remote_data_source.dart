import 'dart:async';
import 'dart:math';

import '../../../../app/utils/constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/analytics_model.dart';

abstract class AnalyticsRemoteDataSource {
  Future<AnalyticsModel> getAnalytics(
    String deviceId,
    DateTime startDate,
    DateTime endDate,
  );
}

class AnalyticsRemoteDataSourceImpl implements AnalyticsRemoteDataSource {
  final ApiClient apiClient;

  AnalyticsRemoteDataSourceImpl(this.apiClient);

  @override
  Future<AnalyticsModel> getAnalytics(
    String deviceId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    // Generate synthetic analytics data for the given device and date range.
    // This implementation bypasses the HTTP API and provides
    // deterministic yet varied metrics so that the analytics pages can
    // render charts and statistics during offline demos.  A small
    // delay simulates network latency.
    await Future.delayed(const Duration(seconds: 1));
    final rand = Random(deviceId.hashCode);

    // Generate a series of data points between the start and end dates.
    // We'll create one data point every hour within the selected range.
    final List<TemperatureDataModel> temperatureHistory = [];
    final List<ShotCountDataModel> shotCountHistory = [];
    final totalHours = endDate.difference(startDate).inHours;
    for (int i = 0; i <= totalHours; i++) {
      final ts = startDate.add(Duration(hours: i));
      // Temperature oscillates between 60 and 90 degrees with some noise.
      final tempValue = 60 + rand.nextDouble() * 30;
      temperatureHistory.add(TemperatureDataModel(timestamp: ts, value: tempValue));
      // Shot count increases over time; use a base plus random increment.
      final shotValue = 500 + (i * 5) + rand.nextInt(20);
      shotCountHistory.add(ShotCountDataModel(timestamp: ts, count: shotValue));
    }

    // Derive the latest metrics from the last point in the history.
    final lastTemp = temperatureHistory.isNotEmpty ? temperatureHistory.last.value : null;
    final lastShot = shotCountHistory.isNotEmpty ? shotCountHistory.last.count : null;
    final cycleTime = 5 + rand.nextDouble() * 15; // seconds
    final vibration = rand.nextDouble() * 10; // arbitrary units

    return AnalyticsModel(
      deviceId: deviceId,
      temperature: lastTemp,
      shotCount: lastShot,
      cycleTime: cycleTime,
      vibration: vibration,
      timestamp: DateTime.now(),
      temperatureHistory: temperatureHistory,
      shotCountHistory: shotCountHistory,
    );
  }
}
