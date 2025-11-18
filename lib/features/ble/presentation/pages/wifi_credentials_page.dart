import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/utils/validators.dart';
import '../../../../app/widgets/custom_button.dart';
import '../../../../app/widgets/custom_text_field.dart';
import '../controllers/ble_wifi_controller.dart';

/// Page for entering WiFi SSID and password to configure the BLE device.
///
/// After the user selects a BLE device and a connection is established,
/// this screen appears to allow entry of the WiFi credentials.  When
/// submitted, the credentials are sent over BLE and the flow
/// continues to the pairing success page.
class WifiCredentialsPage extends StatefulWidget {
  const WifiCredentialsPage({super.key});

  @override
  State<WifiCredentialsPage> createState() => _WifiCredentialsPageState();
}

class _WifiCredentialsPageState extends State<WifiCredentialsPage> {
  late final BleWifiController _bleController;
  final _formKey = GlobalKey<FormState>();
  final _ssidController = TextEditingController();
  final _passwordController = TextEditingController();
  final RxBool _obscurePassword = true.obs;

  @override
  void initState() {
    super.initState();
    // Retrieve the controller instance created by the route binding.
    _bleController = Get.find<BleWifiController>();
  }

  @override
  void dispose() {
    _ssidController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      _bleController.submitWifiCredentials(
        _ssidController.text.trim(),
        _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final device = _bleController.device;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Configure WiFi',
          style: AppTextStyles.h3,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Device Info
              if (device != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: AppColors.cardShadow,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.bluetooth,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              device.name.isNotEmpty ? device.name : 'Unknown',
                              style: AppTextStyles.h4.copyWith(color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'ID: ${device.id}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              // Instructions
              Text(
                'Enter WiFi Details',
                style: AppTextStyles.h5,
              ),
              const SizedBox(height: 8),
              Text(
                'Provide the SSID and password for the network you want the device to connect to.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // SSID
                    CustomTextField(
                      controller: _ssidController,
                      label: 'WiFi SSID',
                      hint: 'Enter network name',
                      validator: (value) => Validators.required(value, 'SSID'),
                      prefixIcon: const Icon(Icons.wifi),
                    ),
                    const SizedBox(height: 20),
                    // Password
                    Obx(() => CustomTextField(
                          controller: _passwordController,
                          label: 'WiFi Password',
                          hint: 'Enter network password',
                          obscureText: _obscurePassword.value,
                          validator: Validators.wifiPassword,
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword.value ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            ),
                            onPressed: () => _obscurePassword.value = !_obscurePassword.value,
                          ),
                        )),
                    const SizedBox(height: 32),
                    Obx(() => CustomButton(
                          text: 'Send Credentials',
                          isLoading: _bleController.isSending.value,
                          onPressed: _bleController.isSending.value ? null : _handleSubmit,
                          icon: Icons.send,
                        )),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
