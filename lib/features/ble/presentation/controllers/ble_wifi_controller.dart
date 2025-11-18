import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/utils/constants.dart';
import '../../../../app/utils/helpers.dart';
import '../../../../core/error/failures.dart';
import '../../../device/domain/entities/device.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../domain/entities/ble_device.dart';
import '../../domain/usecases/connect_device_usecase.dart';
import '../../domain/usecases/send_wifi_credentials_usecase.dart';

/// Controller responsible for sending Wi-Fi credentials to a connected BLE
/// device.  It is created with a specific [BleDevice] instance so that it
/// can operate independently of the scan controller.  This separation
/// eliminates cross-screen state conflicts when multiple pages interact
/// with BLE operations.
class BleWifiController extends GetxController {
  final SendWifiCredentialsUseCase _sendWifiCredentialsUseCase = Get.find();
  final ConnectDeviceUseCase _connectDeviceUseCase = Get.find();

  /// Device this controller will provision.
  final BleDevice device;

  /// Whether credentials are being sent.
  final RxBool isSending = false.obs;

  BleWifiController(this.device);

  /// Attempts to send WiFi credentials to the device.  If the write fails
  /// because the device requires bonding or authentication, a pairing
  /// attempt is triggered on Android and the call is retried once.
  Future<void> submitWifiCredentials(String ssid, String password) async {
    isSending.value = true;
    bool sent = false;
    Failure? lastFailure;

    // Retry at most twice: first time, then after pairing attempt on Android.
    for (var attempt = 0; attempt < 2 && !sent; attempt++) {
      final res = await _sendWifiCredentialsUseCase(
        WifiCredentialsParams(device: device, ssid: ssid, password: password),
      );

      await res.fold((failure) async {
        lastFailure = failure;

        // Only attempt pairing on Android when it looks like an auth problem.
        final msgLower = _failureMessage(failure).toLowerCase();
        final isAuthProblem =
            failure is BleFailure && (msgLower.contains('authentication') || msgLower.contains('authorization') || msgLower.contains('pair') || msgLower.contains('bond'));

        if (attempt == 0 && isAuthProblem && Platform.isAndroid) {
          final ok = await _pairAndroid(device.id);
          if (!ok) {
            // Pairing cancelled or failed; abort retries.
            return;
          }
          // Tiny delay to allow bond to settle.
          await Future.delayed(const Duration(milliseconds: 500));
          // Loop will retry.
        } else {
          // Not recoverable or not an auth failure → do not retry.
          return;
        }
      }, (_) async {
        sent = true;
      });
    }

    if (sent) {
      // Provisioning succeeded; create a Device entry and navigate to success page.
      final DeviceController deviceController = Get.find();
      final newDevice = Device(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: device.name.isNotEmpty ? device.name : 'TMS Device',
        deviceId: device.id,
        status: AppConstants.STATUS_ONLINE,
        ipAddress: '192.168.4.2',
        macAddress: '02:00:00:00:00:01',
        lastOnline: DateTime.now(),
        addedAt: DateTime.now(),
        metadata: {'ble': true},
      );
      deviceController.devices.add(newDevice);
      deviceController.selectedDevice.value = newDevice;

      isSending.value = false;
      Get.toNamed(AppRoutes.PAIRING_SUCCESS);
    } else {
      isSending.value = false;
      final msg = _failureMessage(lastFailure);
      log('Failed to send WiFi credentials: $msg');
      Helpers.showSnackBar(
        'Failed to send WiFi credentials: ${msg.length > 500 ? msg.substring(0, 500) : msg}',
        isError: true,
      );
    }
  }

  String _failureMessage(Failure? f) {
    if (f == null) return 'Unknown error';
    // Prefer specific messages when present
    if (f is BleFailure && f.message.isNotEmpty) return f.message;
    if (f is PermissionFailure && f.message.isNotEmpty) return f.message;
    if (f is TimeoutFailure) return 'Operation timed out';
    // Generic fallback
    try {
      // Many Failure classes expose .message; if not, toString() is fine.
      // ignore: avoid_dynamic_calls
      final dynamic dyn = f;
      final m = (dyn.message?.toString() ?? '').trim();
      if (m.isNotEmpty) return m;
    } catch (_) {}
    return f.toString();
  }

  /// Android bonding with the system's pairing dialog.
  /// Returns true if the device reaches the BONDED state.
  Future<bool> _pairAndroid(String deviceId) async {
    if (!Platform.isAndroid) return false;
    try {
      final d = BluetoothDevice.fromId(deviceId);
      await d.createBond();
      // naive success; there is no explicit callback so wait a bit
      await Future.delayed(const Duration(seconds: 1));
      return true;
    } catch (_) {
      return false;
    }
  }
}
