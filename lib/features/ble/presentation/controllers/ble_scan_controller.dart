import 'dart:async';
import 'dart:io';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/utils/helpers.dart';
import '../../data/datasources/ble_remote_data_source.dart';
import '../../domain/entities/ble_device.dart';

class BleScanController extends GetxController {
  late final BleRemoteDataSource dataSource;

  BleScanController({BleRemoteDataSource? dataSource}) {
    this.dataSource = dataSource ?? Get.find<BleRemoteDataSource>();
  }

  // UI state
  final RxBool isScanning = false.obs;
  final RxBool isConnecting = false.obs;
  final Rx<BluetoothAdapterState> adapterState =
      BluetoothAdapterState.unknown.obs;

  // Device lists
  final RxList<BleDevice> advertised = <BleDevice>[].obs;
  final RxList<BleDevice> paired = <BleDevice>[].obs;

  // Subscriptions
  StreamSubscription<List<BleDevice>>? _scanStreamSub;
  StreamSubscription<BluetoothAdapterState>? _adapterSub;
  StreamSubscription<bool>? _scanStateSub;

  @override
  void onInit() {
    super.onInit();

    // Track adapter state
    _adapterSub = FlutterBluePlus.adapterState.listen((s) async {
      adapterState.value = s;
      if (s == BluetoothAdapterState.on && isScanning.isFalse) {
        await startScan();
      } else if (s != BluetoothAdapterState.on) {
        advertised.clear();
        isScanning.value = false;
      }
    });

    // Track scanning state from plugin to keep UI in sync
    _scanStateSub = FlutterBluePlus.isScanning.listen((s) {
      isScanning.value = s;
    });

    // Seed paired list once
    _loadBonded();
  }

  Future<void> _loadBonded() async {
    final list = await dataSource.bondedDevices();
    paired.assignAll(
      list.map((m) => BleDevice(id: m.id, name: m.name, rssi: m.rssi)),
    );
  }

  /// Request runtime permissions where they actually exist.
  ///
  /// - iOS: CoreBluetooth shows its own system dialog; permission_handler
  ///   Bluetooth permissions are not used → always return true.
  /// - Android: request bluetoothScan / bluetoothConnect / locationWhenInUse.
  Future<bool> _requestPermissions() async {
    if (Platform.isIOS) {
      // iOS permission is handled by CoreBluetooth / system dialog.
      return true;
    }

    final perms = <Permission>[
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ];

    final statuses = await perms.request();
    return statuses.values.every((s) => s.isGranted);
  }

  Future<void> startScan() async {
    if (adapterState.value != BluetoothAdapterState.on) {
      return;
    }

    if (!(await _requestPermissions())) {
      Helpers.showSnackBar('Bluetooth permission required', isError: true);
      return;
    }

    if (FlutterBluePlus.isScanningNow) {
      // Already scanning; no-op
      return;
    }

    // Clear previous results and listen to data-source stream
    advertised.clear();
    await _scanStreamSub?.cancel();
    _scanStreamSub = dataSource.scanDevices().listen((list) {
      advertised.assignAll(
        list.map(
              (m) => BleDevice(id: m.id, name: m.name, rssi: m.rssi),
        ),
      );
    }, onError: (e) {
      Helpers.showSnackBar(e.toString(), isError: true);
    });

    // Start a continuous scan (no timeout). Do not pass zero-duration timeouts.
    try {
      await FlutterBluePlus.startScan(
        androidUsesFineLocation: true, // ignored on iOS, safe to keep
      );
    } catch (e) {
      Helpers.showSnackBar('Scan failed: $e', isError: true);
    }
  }

  Future<void> stopScan() async {
    try {
      await FlutterBluePlus.stopScan();
    } catch (_) {
      // ignore
    }
  }

  Future<void> onTapAdvertised(BleDevice d) async {
    await _connectAndGo(d);
  }

  Future<void> onTapPaired(BleDevice d) async {
    // Already bonded: go directly to Wi-Fi credentials page.
    Get.toNamed(AppRoutes.WIFI_CREDENTIALS, arguments: d);
  }

  Future<void> _connectAndGo(BleDevice device) async {
    isConnecting.value = true;
    try {
      await stopScan();
      await dataSource.connect(device.id);
      isConnecting.value = false;
      Get.toNamed(AppRoutes.WIFI_CREDENTIALS, arguments: device);
    } catch (e) {
      isConnecting.value = false;
      Helpers.showSnackBar('Failed to connect: $e', isError: true);
    }
  }

  Future<void> enableBluetooth() async {
    if (Platform.isAndroid) {
      try {
        await FlutterBluePlus.turnOn(timeout: 30);
      } catch (_) {
        // ignore
      }
    } else {
      Helpers.showSnackBar(
        'Please enable Bluetooth in Settings',
        isError: false,
      );
    }
  }

  @override
  void onClose() {
    _scanStreamSub?.cancel();
    _adapterSub?.cancel();
    _scanStateSub?.cancel();
    stopScan();
    super.onClose();
  }
}
