import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/device_repository.dart';

class ResetDeviceUseCase implements UseCase<void, ResetDeviceParams> {
  final DeviceRepository repository;

  ResetDeviceUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(ResetDeviceParams params) async {
    return await repository.resetDevice(params.deviceId);
  }
}

class ResetDeviceParams {
  final String deviceId;

  ResetDeviceParams({required this.deviceId});
}
