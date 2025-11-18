import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/ble_device.dart';
import '../repositories/ble_repository.dart';

class ConnectDeviceUseCase extends UseCase<void, BleDevice> {
  final BleRepository repository;
  ConnectDeviceUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(BleDevice device) {
    return repository.connect(device);
  }
}
