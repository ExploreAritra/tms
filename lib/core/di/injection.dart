import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
// BLE dependencies
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/analytics/data/datasources/analytics_remote_data_source.dart';
import '../../features/analytics/data/repositories/analytics_repository_impl.dart';
import '../../features/analytics/domain/repositories/analytics_repository.dart';
import '../../features/analytics/domain/usecases/get_analytics_usecase.dart';
import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_cached_user_usecase.dart';
import '../../features/auth/domain/usecases/is_device_added.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/ble/data/datasources/ble_remote_data_source.dart';
import '../../features/ble/data/repositories/ble_repository_impl.dart';
import '../../features/ble/domain/repositories/ble_repository.dart';
import '../../features/ble/domain/usecases/connect_device_usecase.dart';
import '../../features/ble/domain/usecases/scan_ble_devices_usecase.dart';
import '../../features/ble/domain/usecases/send_wifi_credentials_usecase.dart';
import '../../features/device/data/datasources/device_local_data_source.dart';
import '../../features/device/data/datasources/device_remote_data_source.dart';
import '../../features/device/data/repositories/device_repository_impl.dart';
import '../../features/device/domain/repositories/device_repository.dart';
import '../../features/device/domain/usecases/add_device_usecase.dart';
import '../../features/device/domain/usecases/get_device_detail_usecase.dart';
import '../../features/device/domain/usecases/get_devices_usecase.dart';
import '../../features/device/domain/usecases/pair_device_usecase.dart';
import '../../features/device/domain/usecases/reset_device_usecase.dart';
import '../network/api_client.dart';
import '../network/network_info.dart';

class DependencyInjection {
  static Future<void> init() async {
    // External
    final sharedPreferences = await SharedPreferences.getInstance();
    Get.put(sharedPreferences, permanent: true);
    Get.put(Dio(), permanent: true);
    Get.put(Connectivity(), permanent: true);

    // Core
    Get.put<NetworkInfo>(NetworkInfoImpl(Get.find()), permanent: true);
    Get.put<ApiClient>(ApiClient(Get.find()), permanent: true);

    // Auth
    Get.put<AuthLocalDataSource>(AuthLocalDataSourceImpl(Get.find()), permanent: true);
    Get.put<AuthRemoteDataSource>(
      AuthRemoteDataSourceImpl(Get.find()),
      permanent: true,
    );
    Get.put<AuthRepository>(
      AuthRepositoryImpl(
        remoteDataSource: Get.find(),
        localDataSource: Get.find(),
        networkInfo: Get.find(),
      ),
      permanent: true,
    );
    Get.put<LoginUseCase>(LoginUseCase(Get.find()), permanent: true);
    Get.put<LogoutUseCase>(LogoutUseCase(Get.find()), permanent: true);
    Get.put<GetCachedUserUseCase>(GetCachedUserUseCase(Get.find()), permanent: true);
    Get.put<IsDeviceAdded>(IsDeviceAdded(Get.find()), permanent: true);

    // Device
    Get.put<DeviceLocalDataSource>(
      DeviceLocalDataSourceImpl(Get.find()),
      permanent: true,
    );
    Get.put<DeviceRemoteDataSource>(
      DeviceRemoteDataSourceImpl(Get.find()),
      permanent: true,
    );
    Get.put<DeviceRepository>(
      DeviceRepositoryImpl(
        remoteDataSource: Get.find(),
        localDataSource: Get.find(),
        networkInfo: Get.find(),
      ),
      permanent: true,
    );
    Get.put<AddDeviceUseCase>(AddDeviceUseCase(Get.find()), permanent: true);
    Get.put<PairDeviceUseCase>(PairDeviceUseCase(Get.find()), permanent: true);
    Get.put<ResetDeviceUseCase>(ResetDeviceUseCase(Get.find()), permanent: true);
    Get.put<GetDevicesUseCase>(GetDevicesUseCase(Get.find()), permanent: true);
    Get.put<GetDeviceDetailUseCase>(GetDeviceDetailUseCase(Get.find()), permanent: true);

    // Analytics
    Get.put<AnalyticsRemoteDataSource>(
      AnalyticsRemoteDataSourceImpl(Get.find()),
      permanent: true,
    );
    Get.put<AnalyticsRepository>(
      AnalyticsRepositoryImpl(
        remoteDataSource: Get.find(),
        networkInfo: Get.find(),
      ),
      permanent: true,
    );
    Get.put<GetAnalyticsUseCase>(GetAnalyticsUseCase(Get.find()), permanent: true);

    // BLE

    // Remote data source for BLE using the reactive BLE instance.
    Get.put<BleRemoteDataSource>(
      BleRemoteDataSourceImpl(FlutterBluePlus()),
      permanent: true,
    );
    // Repository for BLE operations.
    Get.put<BleRepository>(
      BleRepositoryImpl(
        remoteDataSource: Get.find(),
      ),
      permanent: true,
    );
    // Use cases for BLE.
    Get.put<ScanBleDevicesUseCase>(ScanBleDevicesUseCase(Get.find()), permanent: true);
    Get.put<ConnectDeviceUseCase>(ConnectDeviceUseCase(Get.find()), permanent: true);
    Get.put<SendWifiCredentialsUseCase>(SendWifiCredentialsUseCase(Get.find()), permanent: true);
  }
}
