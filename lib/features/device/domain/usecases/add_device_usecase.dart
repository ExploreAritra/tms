import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/device.dart';
import '../repositories/device_repository.dart';

class AddDeviceUseCase implements UseCase<Device, AddDeviceParams> {
  final DeviceRepository repository;

  AddDeviceUseCase(this.repository);

  @override
  Future<Either<Failure, Device>> call(AddDeviceParams params) async {
    return await repository.addDevice(params.deviceId, params.name);
  }
}

class AddDeviceParams {
  final String deviceId;
  final String name;

  AddDeviceParams({required this.deviceId, required this.name});
}
