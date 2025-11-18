import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../controllers/device_controller.dart';

class PairingPage extends StatefulWidget {
  const PairingPage({super.key});

  @override
  State<PairingPage> createState() => _PairingPageState();
}

class _PairingPageState extends State<PairingPage> {
  final _deviceController = Get.find<DeviceController>();

  @override
  void initState() {
    super.initState();
    _startPairing();
  }

  void _startPairing() {
    final args = Get.arguments as Map<String, dynamic>;
    final ssid = args['ssid'] as String;
    final password = args['password'] as String;

    _deviceController.pairDeviceWithWifi(ssid, password);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animation Container
                Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Obx(
                    () => Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 160,
                          height: 160,
                          child: CircularProgressIndicator(
                            value: _deviceController.pairingProgress.value,
                            strokeWidth: 8,
                            backgroundColor: AppColors.textHint.withOpacity(0.2),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                          ),
                        ),
                        Icon(
                          _deviceController.pairingProgress.value == 1.0 ? Icons.check_circle : Icons.sync,
                          size: 80,
                          color: _deviceController.pairingProgress.value == 1.0 ? AppColors.success : AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                // Title
                Text(
                  'Pairing Device',
                  style: AppTextStyles.h3,
                ),
                const SizedBox(height: 16),
                // Status Text
                Obx(
                  () => Text(
                    _deviceController.pairingStatus.value,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Progress Percentage
                Obx(
                  () => Text(
                    '${(_deviceController.pairingProgress.value * 100).toInt()}%',
                    style: AppTextStyles.h4.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                // Progress Steps
                Obx(
                  () => _buildProgressSteps(_deviceController.pairingProgress.value),
                ),
                const Spacer(),
                // Instructions
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.info.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: AppColors.info,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Please keep the device powered on during pairing',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressSteps(double progress) {
    return Column(
      children: [
        _buildStepItem(
          'Connecting to device',
          progress >= 0.2,
          isActive: progress < 0.5,
        ),
        _buildStepItem(
          'Sending WiFi credentials',
          progress >= 0.5,
          isActive: progress >= 0.5 && progress < 0.8,
        ),
        _buildStepItem(
          'Configuring device',
          progress >= 0.8,
          isActive: progress >= 0.8 && progress < 1.0,
        ),
        _buildStepItem(
          'Finalizing setup',
          progress >= 1.0,
          isActive: progress >= 1.0,
        ),
      ],
    );
  }

  Widget _buildStepItem(String text, bool isCompleted, {bool isActive = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isCompleted
                  ? AppColors.success
                  : isActive
                      ? AppColors.primary
                      : AppColors.textHint.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                isCompleted ? Icons.check : Icons.circle,
                size: isCompleted ? 18 : 8,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isCompleted || isActive ? AppColors.textPrimary : AppColors.textSecondary,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
