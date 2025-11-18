import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/ble_device.dart';
import '../../domain/repositories/ble_repository.dart';
import '../datasources/ble_remote_data_source.dart';

/// BLE repository that wraps a remote data source (flutter_reactive_ble)
/// and converts exceptions into domain Failures.
class BleRepositoryImpl implements BleRepository {
  final BleRemoteDataSource remoteDataSource;

  BleRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, Stream<List<BleDevice>>>> scanDevices() async {
    try {
      final stream = remoteDataSource.scanDevices().map(
            (models) => models.map((m) => m.toEntity()).toList(),
          );
      return Right(stream);
    } on PermissionException catch (e) {
      return Left(PermissionFailure(e.message));
    } on BleException catch (e) {
      return Left(BleFailure(e.message));
    } on TimeoutException {
      return const Left(TimeoutFailure());
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> connect(BleDevice device) async {
    try {
      await remoteDataSource.connect(device.id);
      return const Right(null);
    } on PermissionException catch (e) {
      return Left(PermissionFailure(e.message));
    } on BleException catch (e) {
      return Left(BleFailure(e.message));
    } on TimeoutException {
      return const Left(TimeoutFailure());
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> sendWifiCredentials(
    BleDevice device,
    String ssid,
    String password,
  ) async {
    try {
      await remoteDataSource.sendWifiCredentials(device.id, ssid, password);
      return const Right(null);
    } on PermissionException catch (e) {
      return Left(PermissionFailure(e.message));
    } on BleException catch (e) {
      return Left(BleFailure(e.message));
    } on TimeoutException {
      return const Left(TimeoutFailure());
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }
}
