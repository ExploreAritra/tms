// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyticsModel _$AnalyticsModelFromJson(Map<String, dynamic> json) =>
    AnalyticsModel(
      deviceId: json['deviceId'] as String,
      temperature: (json['temperature'] as num?)?.toDouble(),
      shotCount: (json['shotCount'] as num?)?.toInt(),
      cycleTime: (json['cycleTime'] as num?)?.toDouble(),
      vibration: (json['vibration'] as num?)?.toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      temperatureHistory: (json['temperatureHistory'] as List<dynamic>?)
          ?.map((e) => TemperatureDataModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      shotCountHistory: (json['shotCountHistory'] as List<dynamic>?)
          ?.map((e) => ShotCountDataModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$AnalyticsModelToJson(AnalyticsModel instance) =>
    <String, dynamic>{
      'deviceId': instance.deviceId,
      'temperature': instance.temperature,
      'shotCount': instance.shotCount,
      'cycleTime': instance.cycleTime,
      'vibration': instance.vibration,
      'timestamp': instance.timestamp.toIso8601String(),
      'temperatureHistory':
          instance.temperatureHistory?.map((e) => e.toJson()).toList(),
      'shotCountHistory':
          instance.shotCountHistory?.map((e) => e.toJson()).toList(),
    };

TemperatureDataModel _$TemperatureDataModelFromJson(
        Map<String, dynamic> json) =>
    TemperatureDataModel(
      timestamp: DateTime.parse(json['timestamp'] as String),
      value: (json['value'] as num).toDouble(),
    );

Map<String, dynamic> _$TemperatureDataModelToJson(
        TemperatureDataModel instance) =>
    <String, dynamic>{
      'timestamp': instance.timestamp.toIso8601String(),
      'value': instance.value,
    };

ShotCountDataModel _$ShotCountDataModelFromJson(Map<String, dynamic> json) =>
    ShotCountDataModel(
      timestamp: DateTime.parse(json['timestamp'] as String),
      count: (json['count'] as num).toInt(),
    );

Map<String, dynamic> _$ShotCountDataModelToJson(ShotCountDataModel instance) =>
    <String, dynamic>{
      'timestamp': instance.timestamp.toIso8601String(),
      'count': instance.count,
    };
