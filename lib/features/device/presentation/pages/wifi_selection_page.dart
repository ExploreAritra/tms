import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/utils/helpers.dart';
import '../../../../app/utils/validators.dart';
import '../../../../app/widgets/custom_button.dart';
import '../../../../app/widgets/custom_text_field.dart';
import '../controllers/device_controller.dart';
import '../widgets/wifi_list_item.dart';

class WifiSelectionPage extends StatefulWidget {
  const WifiSelectionPage({super.key});

  @override
  State<WifiSelectionPage> createState() => _WifiSelectionPageState();
}

class _WifiSelectionPageState extends State<WifiSelectionPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _deviceController = Get.find<DeviceController>();
  final RxString selectedSsid = ''.obs;
  final RxBool obscurePassword = true.obs;

  @override
  void initState() {
    super.initState();
    _deviceController.scanWifiNetworks();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _handleConnect() {
    if (selectedSsid.value.isEmpty) {
      Helpers.showSnackBar('Please select a WiFi network', isError: true);
      return;
    }

    if (_formKey.currentState!.validate()) {
      Get.toNamed(
        AppRoutes.PAIRING,
        arguments: {
          'ssid': selectedSsid.value,
          'password': _passwordController.text,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select WiFi Network'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: AppColors.surface,
              child: Column(
                children: [
                  const Icon(
                    Icons.wifi,
                    size: 48,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Connect to WiFi',
                    style: AppTextStyles.h4,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Select your WiFi network to connect the device',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            // WiFi Networks List
            Expanded(
              child: Obx(
                () {
                  if (_deviceController.isScanning.value) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Scanning for WiFi networks...'),
                        ],
                      ),
                    );
                  }

                  if (_deviceController.wifiNetworks.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.wifi_off,
                            size: 64,
                            color: AppColors.textHint,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No WiFi networks found',
                            style: AppTextStyles.bodyMedium,
                          ),
                          const SizedBox(height: 24),
                          CustomButton(
                            text: 'Scan Again',
                            onPressed: () => _deviceController.scanWifiNetworks(),
                            width: 200,
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _deviceController.wifiNetworks.length,
                    itemBuilder: (context, index) {
                      final ssid = _deviceController.wifiNetworks[index];
                      return Obx(
                        () => WifiListItem(
                          ssid: ssid,
                          isSelected: selectedSsid.value == ssid,
                          onTap: () => selectedSsid.value = ssid,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            // WiFi Password Section
            Obx(
              () => selectedSsid.value.isNotEmpty
                  ? Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, -5),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Selected: ${selectedSsid.value}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Obx(
                              () => CustomTextField(
                                controller: _passwordController,
                                label: 'WiFi Password',
                                hint: 'Enter WiFi password',
                                obscureText: obscurePassword.value,
                                validator: Validators.wifiPassword,
                                prefixIcon: const Icon(Icons.lock_outlined),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    obscurePassword.value ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () => obscurePassword.value = !obscurePassword.value,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            CustomButton(
                              text: 'Connect',
                              onPressed: _handleConnect,
                              icon: Icons.arrow_forward,
                            ),
                          ],
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
