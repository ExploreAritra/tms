import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/device.dart';

part 'device_model.g.dart';

@JsonSerializable()
class DeviceModel extends Device {
  const DeviceModel({
    required String id,
    required String name,
    required String deviceId,
    required String status,
    String? ipAddress,
    String? macAddress,
    DateTime? lastOnline,
    DateTime? addedAt,
    Map<String, dynamic>? metadata,
  }) : super(
          id: id,
          name: name,
          deviceId: deviceId,
          status: status,
          ipAddress: ipAddress,
          macAddress: macAddress,
          lastOnline: lastOnline,
          addedAt: addedAt,
          metadata: metadata,
        );

  factory DeviceModel.fromJson(Map<String, dynamic> json) => _$DeviceModelFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceModelToJson(this);

  factory DeviceModel.fromEntity(Device device) {
    return DeviceModel(
      id: device.id,
      name: device.name,
      deviceId: device.deviceId,
      status: device.status,
      ipAddress: device.ipAddress,
      macAddress: device.macAddress,
      lastOnline: device.lastOnline,
      addedAt: device.addedAt,
      metadata: device.metadata,
    );
  }
}
