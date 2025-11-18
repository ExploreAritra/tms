import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/utils/helpers.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/device.dart';
import '../../domain/usecases/add_device_usecase.dart';
import '../../domain/usecases/get_device_detail_usecase.dart';
import '../../domain/usecases/get_devices_usecase.dart';
import '../../domain/usecases/pair_device_usecase.dart';
import '../../domain/usecases/reset_device_usecase.dart';

class DeviceController extends GetxController {
  final AddDeviceUseCase _addDeviceUseCase = Get.find();
  final PairDeviceUseCase _pairDeviceUseCase = Get.find();
  final ResetDeviceUseCase _resetDeviceUseCase = Get.find();
  final GetDevicesUseCase _getDevicesUseCase = Get.find();
  final GetDeviceDetailUseCase _getDeviceDetailUseCase = Get.find();

  final RxList<Device> devices = <Device>[].obs;
  final Rx<Device?> selectedDevice = Rx<Device?>(null);
  final RxList<String> wifiNetworks = <String>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isScanning = false.obs;
  final RxBool isPairing = false.obs;
  final RxString pairingStatus = ''.obs;
  final RxDouble pairingProgress = 0.0.obs;

  var deviceId = 'TMS008'.obs;
  var machineId = 'YIZUMI008'.obs;

  var totalShotCount = 642.obs;
  var avgShotCount = 580.obs;
  var toolUpTime = '8hrs'.obs;
  var toolTemp = '70°C'.obs;
  var cycleTime = '32s'.obs;
  var totalShotRemaining = 17200.obs;

  var machineStatus = true.obs;
  var geoFenceStatus = true.obs;
  final List<AnalyticsInfoModel> analyticsItems = [];

  @override
  void onInit() {
    super.onInit();
    loadDevices();
    _populateAnalyticsItems();
  }

  Future<void> loadDevices() async {
    isLoading.value = true;

    final result = await _getDevicesUseCase(NoParams());

    result.fold(
      (failure) {
        isLoading.value = false;
        Helpers.showSnackBar(failure.message, isError: true);
      },
      (deviceList) {
        isLoading.value = false;
        devices.value = deviceList;
      },
    );
  }

  Future<void> addDevice(String deviceId, String name) async {
    isLoading.value = true;

    final result = await _addDeviceUseCase(
      AddDeviceParams(deviceId: deviceId, name: name),
    );

    result.fold(
      (failure) {
        isLoading.value = false;
        Helpers.showSnackBar(failure.message, isError: true);
      },
      (device) {
        isLoading.value = false;
        selectedDevice.value = device;
        devices.add(device);
        Helpers.showSnackBar('Device added successfully!');
        Get.toNamed(AppRoutes.WIFI_SELECTION);
      },
    );
  }

  Future<void> scanWifiNetworks() async {
    // Request location permission for WiFi scanning
    final status = await Permission.location.request();

    if (status.isGranted) {
      isScanning.value = true;
      wifiNetworks.clear();

      // Simulated WiFi scan (replace with actual implementation)
      await Future.delayed(const Duration(seconds: 2));

      // Mock data - replace with actual WiFi scan
      wifiNetworks.value = [
        'Factory_WiFi_5G',
        'Office_Network',
        'Production_Line_01',
        'Guest_Network',
        'IoT_Devices',
      ];

      isScanning.value = false;
    } else {
      Helpers.showSnackBar(
        'Location permission is required to scan WiFi networks',
        isError: true,
      );
    }
  }

  Future<void> pairDeviceWithWifi(String ssid, String password) async {
    if (selectedDevice.value == null) {
      Helpers.showSnackBar('No device selected', isError: true);
      return;
    }

    isPairing.value = true;
    pairingProgress.value = 0.0;
    pairingStatus.value = 'Connecting to device...';

    // Simulate pairing progress
    _simulatePairingProgress();

    final result = await _pairDeviceUseCase(
      PairDeviceParams(
        deviceId: selectedDevice.value!.deviceId,
        ssid: ssid,
        password: password,
      ),
    );

    result.fold(
      (failure) {
        isPairing.value = false;
        pairingProgress.value = 0.0;
        pairingStatus.value = '';
        Helpers.showSnackBar(failure.message, isError: true);
      },
      (device) {
        isPairing.value = false;
        pairingProgress.value = 1.0;
        pairingStatus.value = 'Pairing successful!';
        selectedDevice.value = device;

        Future.delayed(const Duration(seconds: 1), () {
          Get.offAllNamed(AppRoutes.DEVICE_DETAIL, arguments: device);
        });
      },
    );
  }

  void _simulatePairingProgress() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (isPairing.value) {
        pairingProgress.value = 0.2;
        pairingStatus.value = 'Establishing connection...';
      }
    });

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (isPairing.value) {
        pairingProgress.value = 0.5;
        pairingStatus.value = 'Sending WiFi credentials...';
      }
    });

    Future.delayed(const Duration(milliseconds: 2500), () {
      if (isPairing.value) {
        pairingProgress.value = 0.8;
        pairingStatus.value = 'Configuring device...';
      }
    });

    Future.delayed(const Duration(milliseconds: 3500), () {
      if (isPairing.value) {
        pairingProgress.value = 0.95;
        pairingStatus.value = 'Finalizing setup...';
      }
    });
  }

  Future<void> resetDevice(String deviceId) async {
    final bool? shouldReset = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Reset Device'),
        content: const Text(
          'Are you sure you want to reset this device? All settings will be erased.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text(
              'Reset',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (shouldReset == true) {
      Helpers.showLoadingDialog();
      final result = await _resetDeviceUseCase(ResetDeviceParams(deviceId: deviceId));

      result.fold((failure) {
        Helpers.hideLoadingDialog();
        Helpers.showSnackBar(failure.message, isError: true);
      }, (_) {
        Helpers.hideLoadingDialog();
        Helpers.showSnackBar('Device reset successfully!');
        loadDevices();
      });
    }
  }

  Future<void> getDeviceDetail(String deviceId) async {
    isLoading.value = true;

    final result = await _getDeviceDetailUseCase(
      DeviceDetailParams(deviceId: deviceId),
    );

    result.fold(
      (failure) {
        isLoading.value = false;
        Helpers.showSnackBar(failure.message, isError: true);
      },
      (device) {
        isLoading.value = false;
        selectedDevice.value = device;
      },
    );
  }

  void selectDevice(Device device) {
    selectedDevice.value = device;
  }

  void _populateAnalyticsItems() {
    analyticsItems.addAll([
      AnalyticsInfoModel(title: "TOTAL SHOT COUNT", value: totalShotCount.toString()),
      AnalyticsInfoModel(title: "AVG SHOT COUNT", value: avgShotCount.toString()),
      AnalyticsInfoModel(title: "TOOL UP TIME", value: toolUpTime.value),
      AnalyticsInfoModel(title: "TOOL TEMPERATURE", value: toolTemp.value),
      AnalyticsInfoModel(title: "CYCLE TIME", value: cycleTime.value),
      AnalyticsInfoModel(title: "TOTAL SHOT REMAINING", value: totalShotRemaining.toString()),
      AnalyticsInfoModel(
        title: "MACHINE\n  STATUS",
        isStatusCard: true,
        statusColor: Colors.green.value,
        statusIcon: Icons.album_rounded,
      ),
      AnalyticsInfoModel(
        title: "GEO-FENCE\n  STATUS",
        isStatusCard: true,
        statusColor: Colors.green.value,
        statusIcon: Icons.location_on,
      ),
      AnalyticsInfoModel(
        title: "",
        isStatusCard: true,
        hasCustomChild: true,
        customChild: Image.asset('assets/images/map_ic.png'),
      ),
    ]);
  }
}

class AnalyticsInfoModel {
  final String title;
  final String? value;
  final bool isStatusCard;
  final bool hasCustomChild;
  final dynamic customChild;
  final int? statusColor;
  final dynamic statusIcon;

  AnalyticsInfoModel({
    required this.title,
    this.value,
    this.isStatusCard = false,
    this.hasCustomChild = false,
    this.customChild,
    this.statusColor,
    this.statusIcon,
  });
}
