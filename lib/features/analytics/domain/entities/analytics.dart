import 'package:equatable/equatable.dart';

class Analytics extends Equatable {
  final String deviceId;
  final double? temperature;
  final int? shotCount;
  final double? cycleTime;
  final double? vibration;
  final DateTime timestamp;
  final List<TemperatureData>? temperatureHistory;
  final List<ShotCountData>? shotCountHistory;

  const Analytics({
    required this.deviceId,
    this.temperature,
    this.shotCount,
    this.cycleTime,
    this.vibration,
    required this.timestamp,
    this.temperatureHistory,
    this.shotCountHistory,
  });

  @override
  List<Object?> get props => [
        deviceId,
        temperature,
        shotCount,
        cycleTime,
        vibration,
        timestamp,
        temperatureHistory,
        shotCountHistory,
      ];
}

class TemperatureData extends Equatable {
  final DateTime timestamp;
  final double value;

  const TemperatureData({
    required this.timestamp,
    required this.value,
  });

  @override
  List<Object?> get props => [timestamp, value];
}

class ShotCountData extends Equatable {
  final DateTime timestamp;
  final int count;

  const ShotCountData({
    required this.timestamp,
    required this.count,
  });

  @override
  List<Object?> get props => [timestamp, count];
}
