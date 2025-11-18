import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/device.dart';

abstract class DeviceRepository {
  Future<Either<Failure, Device>> addDevice(String deviceId, String name);
  Future<Either<Failure, Device>> pairDevice(String deviceId, String ssid, String password);
  Future<Either<Failure, void>> resetDevice(String deviceId);
  Future<Either<Failure, List<Device>>> getDevices();
  Future<Either<Failure, Device>> getDeviceDetail(String deviceId);
  Future<Either<Failure, List<String>>> scanWifi();
}
