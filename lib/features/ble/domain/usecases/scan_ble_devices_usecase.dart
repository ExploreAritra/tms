import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/ble_device.dart';
import '../repositories/ble_repository.dart';

class ScanBleDevicesUseCase extends UseCase<Stream<List<BleDevice>>, NoParams> {
  final BleRepository repository;
  ScanBleDevicesUseCase(this.repository);

  @override
  Future<Either<Failure, Stream<List<BleDevice>>>> call(NoParams params) {
    return repository.scanDevices();
  }
}
