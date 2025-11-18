import 'package:get/get.dart';

import '../../features/analytics/presentation/controllers/analytics_controller.dart';
import '../../features/analytics/presentation/pages/analytics_page.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/welcome_page.dart';
import '../../features/ble/domain/entities/ble_device.dart';
// BLE flow imports
import '../../features/ble/presentation/controllers/ble_scan_controller.dart';
import '../../features/ble/presentation/controllers/ble_wifi_controller.dart';
import '../../features/ble/presentation/pages/add_device_page.dart';
import '../../features/ble/presentation/pages/ble_devices_page.dart';
import '../../features/ble/presentation/pages/pairing_success_page.dart';
import '../../features/ble/presentation/pages/wifi_credentials_page.dart';
import '../../features/device/presentation/controllers/device_controller.dart';
import '../../features/device/presentation/pages/device_detail_page.dart';
import '../../features/device/presentation/pages/pairing_page.dart';
import '../../features/device/presentation/pages/reset_device_page.dart';
import '../../features/device/presentation/pages/wifi_selection_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.SPLASH,
      page: () => const SplashPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),
    GetPage(
      name: AppRoutes.WELCOME,
      page: () => const WelcomePage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),
    GetPage(
      name: AppRoutes.LOGIN,
      page: () => const LoginPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),
    GetPage(
      name: AppRoutes.ADD_DEVICE,
      page: () => const AddDevicePage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<DeviceController>(() => DeviceController());
      }),
    ),
    GetPage(
      name: AppRoutes.RESET_DEVICE,
      page: () => const ResetDevicePage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<DeviceController>(() => DeviceController());
      }),
    ),
    GetPage(
      name: AppRoutes.WIFI_SELECTION,
      page: () => const WifiSelectionPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<DeviceController>(() => DeviceController());
      }),
    ),
    GetPage(
      name: AppRoutes.PAIRING,
      page: () => const PairingPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<DeviceController>(() => DeviceController());
      }),
    ),
    GetPage(
      name: AppRoutes.DEVICE_DETAIL,
      page: () => const DeviceDetailPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<DeviceController>(() => DeviceController());
        Get.lazyPut<AnalyticsController>(() => AnalyticsController());
      }),
    ),
    GetPage(
      name: AppRoutes.ANALYTICS,
      page: () => const AnalyticsPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AnalyticsController>(() => AnalyticsController());
      }),
    ),

    // BLE Flow Pages
    GetPage(
      name: AppRoutes.BLE_DEVICES,
      page: () => const BleDevicesPage(),
      binding: BindingsBuilder(() {
        // Provide a scan controller specifically for the BLE devices page.
        Get.lazyPut<BleScanController>(() => BleScanController());
      }),
    ),
    GetPage(
      name: AppRoutes.WIFI_CREDENTIALS,
      page: () => const WifiCredentialsPage(),
      binding: BindingsBuilder(() {
        // When navigating to this page, the selected BleDevice is passed via
        // Get.arguments.  Create a dedicated WiFi controller bound to this
        // device to avoid cross‑page state conflicts.
        final args = Get.arguments;
        if (args is BleDevice) {
          Get.lazyPut<BleWifiController>(() => BleWifiController(args));
        } else {
          throw ArgumentError('BleDevice argument missing for WIFI_CREDENTIALS route');
        }
      }),
    ),
    GetPage(
      name: AppRoutes.PAIRING_SUCCESS,
      page: () => const PairingSuccessPage(),
      // Reuse existing controllers; no binding needed.
    ),
  ];
}
