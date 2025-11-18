import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/widgets/custom_button.dart';
import '../../../device/presentation/controllers/device_controller.dart';

/// Page displayed after the BLE device has been successfully paired
/// and configured.
///
/// Shows a success icon and message along with an action button to
/// continue to the device details screen.  The current device is
/// retrieved from [DeviceController.selectedDevice].
class PairingSuccessPage extends StatelessWidget {
  const PairingSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    final deviceController = Get.find<DeviceController>();
    final device = deviceController.selectedDevice.value;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.success.withOpacity(0.1),
                  ),
                  child: Icon(
                    Icons.check_circle,
                    size: 100,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'Device Paired!',
                  style: AppTextStyles.h2.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your device has been configured successfully.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (device != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    device.name,
                    style: AppTextStyles.h4,
                  ),
                ],
                const SizedBox(height: 48),
                CustomButton(
                  text: 'View Device',
                  onPressed: () {
                    // Navigate to device detail page using selected device's ID.
                    if (device != null) {
                      Get.offAllNamed(AppRoutes.DEVICE_DETAIL, arguments: device);
                    } else {
                      Get.offAllNamed(AppRoutes.ADD_DEVICE);
                    }
                  },
                  color: AppColors.primary,
                  textStyle: AppTextStyles.bodyLarge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
