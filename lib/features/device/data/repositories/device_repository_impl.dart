import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/device.dart';
import '../../domain/repositories/device_repository.dart';
import '../datasources/device_local_data_source.dart';
import '../datasources/device_remote_data_source.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  final DeviceRemoteDataSource remoteDataSource;
  final DeviceLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  DeviceRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, Device>> addDevice(String deviceId, String name) async {
    if (await networkInfo.isConnected) {
      try {
        final device = await remoteDataSource.addDevice(deviceId, name);
        return Right(device);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, Device>> pairDevice(
    String deviceId,
    String ssid,
    String password,
  ) async {
    try {
      final device = await remoteDataSource.pairDevice(deviceId, ssid, password);
      return Right(device);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on WifiException catch (e) {
      return Left(WifiFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> resetDevice(String deviceId) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.resetDevice(deviceId);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, List<Device>>> getDevices() async {
    if (await networkInfo.isConnected) {
      try {
        final devices = await remoteDataSource.getDevices();
        await localDataSource.cacheDevices(devices);
        return Right(devices);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      try {
        final devices = await localDataSource.getCachedDevices();
        return Right(devices);
      } on CacheException catch (e) {
        return Left(CacheFailure(e.message));
      }
    }
  }

  @override
  Future<Either<Failure, Device>> getDeviceDetail(String deviceId) async {
    if (await networkInfo.isConnected) {
      try {
        final device = await remoteDataSource.getDeviceDetail(deviceId);
        return Right(device);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, List<String>>> scanWifi() async {
    try {
      final networks = await remoteDataSource.scanWifi();
      return Right(networks);
    } on WifiException catch (e) {
      return Left(WifiFailure(e.message));
    }
  }
}
