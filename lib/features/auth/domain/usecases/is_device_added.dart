import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class IsDeviceAdded implements UseCase<bool, NoParams> {
  final AuthRepository repository;

  IsDeviceAdded(this.repository);

  @override
  Future<Either<Failure, bool>> call(NoParams params) async {
    bool isDeviceAdded = await repository.isDeviceAdded();
    return Right(isDeviceAdded);
  }
}
