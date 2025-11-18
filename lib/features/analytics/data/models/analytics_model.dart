import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/analytics.dart';

part 'analytics_model.g.dart';

@JsonSerializable(explicitToJson: true)
class AnalyticsModel extends Analytics {
  @override
  final List<TemperatureDataModel>? temperatureHistory;

  @override
  final List<ShotCountDataModel>? shotCountHistory;

  const AnalyticsModel({
    required String deviceId,
    double? temperature,
    int? shotCount,
    double? cycleTime,
    double? vibration,
    required DateTime timestamp,
    this.temperatureHistory,
    this.shotCountHistory,
  }) : super(
          deviceId: deviceId,
          temperature: temperature,
          shotCount: shotCount,
          cycleTime: cycleTime,
          vibration: vibration,
          timestamp: timestamp,
          temperatureHistory: temperatureHistory,
          shotCountHistory: shotCountHistory,
        );

  factory AnalyticsModel.fromJson(Map<String, dynamic> json) => _$AnalyticsModelFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyticsModelToJson(this);
}

@JsonSerializable()
class TemperatureDataModel extends TemperatureData {
  const TemperatureDataModel({
    required DateTime timestamp,
    required double value,
  }) : super(timestamp: timestamp, value: value);

  factory TemperatureDataModel.fromJson(Map<String, dynamic> json) => _$TemperatureDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$TemperatureDataModelToJson(this);
}

@JsonSerializable()
class ShotCountDataModel extends ShotCountData {
  const ShotCountDataModel({
    required DateTime timestamp,
    required int count,
  }) : super(timestamp: timestamp, count: count);

  factory ShotCountDataModel.fromJson(Map<String, dynamic> json) => _$ShotCountDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$ShotCountDataModelToJson(this);
}
