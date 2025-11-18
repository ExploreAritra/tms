import '../../domain/entities/ble_device.dart';

/// Data model representing a BLE device.
///
/// The model extends the domain entity and may include additional
/// fields or methods for converting to/from plugin specific types.
class BleDeviceModel extends BleDevice {
  const BleDeviceModel({required String id, required String name, required int rssi})
      : super(id: id, name: name, rssi: rssi);

  /// Creates a [BleDeviceModel] from the plugin’s [DiscoveredDevice].
  ///
  /// This factory is defined in the data layer to avoid leaking
  /// plugin dependencies into the domain layer.  Consumers should
  /// construct models in the remote data source.
  factory BleDeviceModel.fromDiscoveredDevice(dynamic device) {
    // The parameter type is dynamic to avoid importing the BLE plugin
    // here.  The remote data source handles the conversion and
    // ensures the correct type is passed.
    return BleDeviceModel(
      id: device.id as String,
      name: (device.name ?? '') as String,
      rssi: device.rssi as int,
    );
  }

  BleDevice toEntity() => BleDevice(id: id, name: name, rssi: rssi);
}