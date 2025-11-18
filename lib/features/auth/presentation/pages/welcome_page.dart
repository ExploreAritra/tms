import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tms_app/app/widgets/powered_by_widget.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/widgets/custom_button.dart';

/// The initial landing screen for the TMS app.
///
/// According to the information architecture document, the welcome
/// page should greet the user with the product’s branding and a
/// visually engaging depiction of the hardware sensor.  This
/// implementation places the device illustration prominently on the
/// screen above the product name and tagline.  A single call‑to‑action
/// button invites the user to continue to the login selection
/// screen.  A dark gradient background ties the design together and
/// matches the industrial aesthetic used throughout the app.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF9A9B9D),
              Color(0xFFECEFE3),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Device illustration
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: 250,
                    ),
                    child: Image.asset(
                      'assets/images/device.png',
                    ),
                  ),
                  const SizedBox(height: 32),
                  // App name
                  Text(
                    'TMS',
                    style: AppTextStyles.h1.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Tool Monitoring System',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Tagline
                  Text(
                    'Monitor and manage your tools\nwith real‑time insights',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 48),
                  // Get Started button
                  CustomButton(
                    text: 'Get Started',
                    onPressed: () {
                      Get.toNamed(AppRoutes.LOGIN);
                    },
                    color: AppColors.primary,
                    textStyle: AppTextStyles.bodyLarge.copyWith(
                      color: AppColors.textAlternate,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Version
                  Text(
                    'Version 1.0.0',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const PoweredByWidget(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
