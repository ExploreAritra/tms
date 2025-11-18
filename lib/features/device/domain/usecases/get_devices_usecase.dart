import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/device.dart';
import '../repositories/device_repository.dart';

class GetDevicesUseCase implements UseCase<List<Device>, NoParams> {
  final DeviceRepository repository;

  GetDevicesUseCase(this.repository);

  @override
  Future<Either<Failure, List<Device>>> call(NoParams params) async {
    return await repository.getDevices();
  }
}
