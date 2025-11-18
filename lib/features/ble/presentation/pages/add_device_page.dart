import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tms_app/app/theme/app_colors.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/widgets/custom_button.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class AddDevicePage extends StatefulWidget {
  const AddDevicePage({super.key});

  @override
  State<AddDevicePage> createState() => _AddDevicePageState();
}

class _AddDevicePageState extends State<AddDevicePage> {
  final _authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        centerTitle: false,
        title: Text(
          'Hi, client!',
          style: AppTextStyles.h2,
        ),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _authController.logout(),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        // Subtle grey gradient background like the mock
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF7A7B7D),
              Color(0xFFECEFE3),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(
                  flex: 3,
                ),
                // Device card with image and bottom label chip
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFECECEC),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.loose,
                    alignment: Alignment.bottomCenter,
                    children: [
                      // Device image
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFF9A9B9D),
                              Color(0xFFECEFE3),
                            ],
                            begin: Alignment.centerRight,
                            end: Alignment.centerLeft,
                          ),
                        ),
                        padding: const EdgeInsets.only(bottom: 40),
                        child: Image.asset(
                          'assets/images/device.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                      // Bottom-left dark label (e.g., “TMS038”)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4B4B4B),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        width: double.infinity,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'TMS038',
                          style: AppTextStyles.h3.copyWith(color: AppColors.textAlternate),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(
                  flex: 1,
                ),
                // + Add device pill button with shadow (centered)
                CustomButton(
                  text: '+ Add device',
                  onPressed: () {
                    // Navigate to the new Bluetooth Classic provisioning flow.
                    Get.toNamed(AppRoutes.BLE_DEVICES);
                  },
                  color: AppColors.primary,
                  textStyle: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.textAlternate,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(
                  flex: 3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
