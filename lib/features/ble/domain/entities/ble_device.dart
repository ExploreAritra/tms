import 'package:equatable/equatable.dart';

/// Represents a Bluetooth Low Energy device discovered during scanning.
///
/// A BLE device is uniquely identified by its `id` (on Android this is
/// typically a MAC address; on iOS it’s a UUID).  The `name` may be
/// empty if the device does not advertise a name.  The `rssi` value
/// indicates the received signal strength indicator and can be used
/// to gauge proximity.
class BleDevice extends Equatable {
  final String id;
  final String name;
  final int rssi;

  const BleDevice({required this.id, required this.name, required this.rssi});

  @override
  List<Object?> get props => [id, name, rssi];
}