import 'package:equatable/equatable.dart';

class Device extends Equatable {
  final String id;
  final String name;
  final String deviceId;
  final String status; // online, offline, alert
  final String? ipAddress;
  final String? macAddress;
  final DateTime? lastOnline;
  final DateTime? addedAt;
  final Map<String, dynamic>? metadata;

  const Device({
    required this.id,
    required this.name,
    required this.deviceId,
    required this.status,
    this.ipAddress,
    this.macAddress,
    this.lastOnline,
    this.addedAt,
    this.metadata,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        deviceId,
        status,
        ipAddress,
        macAddress,
        lastOnline,
        addedAt,
        metadata,
      ];
}
