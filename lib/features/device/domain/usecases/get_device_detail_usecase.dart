import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/device.dart';
import '../repositories/device_repository.dart';

class GetDeviceDetailUseCase implements UseCase<Device, DeviceDetailParams> {
  final DeviceRepository repository;

  GetDeviceDetailUseCase(this.repository);

  @override
  Future<Either<Failure, Device>> call(DeviceDetailParams params) async {
    return await repository.getDeviceDetail(params.deviceId);
  }
}

class DeviceDetailParams {
  final String deviceId;

  DeviceDetailParams({required this.deviceId});
}
