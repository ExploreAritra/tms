// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceModel _$DeviceModelFromJson(Map<String, dynamic> json) => DeviceModel(
      id: json['id'] as String,
      name: json['name'] as String,
      deviceId: json['deviceId'] as String,
      status: json['status'] as String,
      ipAddress: json['ipAddress'] as String?,
      macAddress: json['macAddress'] as String?,
      lastOnline: json['lastOnline'] == null
          ? null
          : DateTime.parse(json['lastOnline'] as String),
      addedAt: json['addedAt'] == null
          ? null
          : DateTime.parse(json['addedAt'] as String),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$DeviceModelToJson(DeviceModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'deviceId': instance.deviceId,
      'status': instance.status,
      'ipAddress': instance.ipAddress,
      'macAddress': instance.macAddress,
      'lastOnline': instance.lastOnline?.toIso8601String(),
      'addedAt': instance.addedAt?.toIso8601String(),
      'metadata': instance.metadata,
    };
