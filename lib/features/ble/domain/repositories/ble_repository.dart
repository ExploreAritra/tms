import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/ble_device.dart';

/// Contract for performing Bluetooth Low Energy operations.
///
/// The repository abstracts away the underlying BLE implementation and
/// exposes a simple API for scanning, connecting, and writing data to
/// peripherals.  Implementations may wrap a local data source or
/// delegate to platform‑specific plugins.
abstract class BleRepository {
  /// Starts scanning for nearby BLE devices and emits a list of
  /// discovered devices whenever the set changes.  The stream
  /// continues to emit values until the subscriber cancels.
  Future<Either<Failure, Stream<List<BleDevice>>>> scanDevices();

  /// Attempts to establish a connection to the given device.  Throws
  /// an exception on failure.
  Future<Either<Failure, void>> connect(BleDevice device);

  /// Sends WiFi credentials to the connected device.  In a real
  /// implementation this would write to a characteristic defined by
  /// the peripheral.  Throws an exception if the write fails or the
  /// device responds with an error.
  Future<Either<Failure, void>> sendWifiCredentials(
    BleDevice device,
    String ssid,
    String password,
  );
}
