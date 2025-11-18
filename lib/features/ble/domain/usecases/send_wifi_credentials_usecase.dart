import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/ble_device.dart';
import '../repositories/ble_repository.dart';

class WifiCredentialsParams {
  final BleDevice device;
  final String ssid;
  final String password;
  WifiCredentialsParams({required this.device, required this.ssid, required this.password});
}

class SendWifiCredentialsUseCase extends UseCase<void, WifiCredentialsParams> {
  final BleRepository repository;
  SendWifiCredentialsUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(WifiCredentialsParams params) {
    return repository.sendWifiCredentials(params.device, params.ssid, params.password);
  }
}
