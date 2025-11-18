import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/device.dart';
import '../repositories/device_repository.dart';

class PairDeviceUseCase implements UseCase<Device, PairDeviceParams> {
  final DeviceRepository repository;

  PairDeviceUseCase(this.repository);

  @override
  Future<Either<Failure, Device>> call(PairDeviceParams params) async {
    return await repository.pairDevice(
      params.deviceId,
      params.ssid,
      params.password,
    );
  }
}

class PairDeviceParams {
  final String deviceId;
  final String ssid;
  final String password;

  PairDeviceParams({
    required this.deviceId,
    required this.ssid,
    required this.password,
  });
}
