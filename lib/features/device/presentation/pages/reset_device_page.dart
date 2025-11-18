import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/utils/validators.dart';
import '../../../../app/widgets/custom_button.dart';
import '../../../../app/widgets/custom_text_field.dart';
import '../controllers/device_controller.dart';

class ResetDevicePage extends StatefulWidget {
  const ResetDevicePage({super.key});

  @override
  State<ResetDevicePage> createState() => _ResetDevicePageState();
}

class _ResetDevicePageState extends State<ResetDevicePage> {
  final _formKey = GlobalKey<FormState>();
  final _deviceIdController = TextEditingController();
  final _deviceController = Get.find<DeviceController>();

  @override
  void dispose() {
    _deviceIdController.dispose();
    super.dispose();
  }

  void _handleReset() {
    if (_formKey.currentState!.validate()) {
      _deviceController.resetDevice(_deviceIdController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reset Device'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Warning Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.error.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.error,
                        size: 40,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Warning',
                              style: AppTextStyles.h5.copyWith(
                                color: AppColors.error,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Resetting will erase all device settings and configurations',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                // Device ID Field
                CustomTextField(
                  controller: _deviceIdController,
                  label: 'Device ID',
                  hint: 'Enter device ID to reset',
                  validator: Validators.deviceId,
                  prefixIcon: const Icon(Icons.devices),
                ),
                const SizedBox(height: 32),
                // Reset Instructions
                Text(
                  'Before Resetting',
                  style: AppTextStyles.h5,
                ),
                const SizedBox(height: 16),
                _buildResetStep(
                  '1',
                  'Backup Important Data',
                  'Save any important configuration or data before proceeding',
                  Icons.backup,
                ),
                const SizedBox(height: 12),
                _buildResetStep(
                  '2',
                  'Power On Device',
                  'Ensure the device is powered on and accessible',
                  Icons.power_settings_new,
                ),
                const SizedBox(height: 12),
                _buildResetStep(
                  '3',
                  'Confirm Device ID',
                  'Double-check that you have entered the correct device ID',
                  Icons.check_circle_outline,
                ),
                const SizedBox(height: 32),
                // What Happens Section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.textHint),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'What happens during reset?',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildBulletPoint('WiFi credentials will be erased'),
                      _buildBulletPoint('Device will return to factory settings'),
                      _buildBulletPoint('All custom configurations will be lost'),
                      _buildBulletPoint('Device needs to be re-paired after reset'),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                // Reset Button
                CustomButton(
                  text: 'Reset Device',
                  onPressed: _handleReset,
                  color: AppColors.error,
                  icon: Icons.refresh,
                ),
                const SizedBox(height: 16),
                // Cancel Button
                CustomButton(
                  text: 'Cancel',
                  onPressed: () => Get.back(),
                  isOutlined: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResetStep(
    String number,
    String title,
    String description,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.textHint),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                number,
                style: AppTextStyles.h5.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            icon,
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(
              Icons.circle,
              size: 6,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
