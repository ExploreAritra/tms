import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tms_app/app/widgets/powered_by_widget.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/widgets/custom_button.dart';
import '../controllers/auth_controller.dart';

/// A login selection screen that matches the design specification.
///
/// The design document for the TMS mobile app shows a full-screen
/// industrial background with two prominent call‑to‑action buttons: one
/// to log in as an OEM user and another to log in as a Supplier.  The
/// previous implementation used email/password fields and a user type
/// picker, which cluttered the interface and didn’t reflect the
/// provided mockups.  This implementation simplifies the login
/// experience for demo purposes:
///
/// * A factory‑themed background image fills the screen with a dark
///   overlay to keep the focus on the foreground content.
/// * A title and subtitle provide context and branding.
/// * Two large buttons allow the user to select their role.  Tapping
///   either button will trigger the login process using a set of
///   predetermined dummy credentials (e.g. `oem@demo.com` or
///   `supplier@demo.com`) so that the app can proceed without an
///   actual backend.
/// * A back arrow returns to the welcome screen.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: MaterialButton(
          shape: const CircleBorder(),
          color: AppColors.primary,
          child: const Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
          onPressed: () => Get.offAllNamed(AppRoutes.WELCOME),
        ),
        leadingWidth: 70,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: Get.height * 0.65),
            child: Image.asset(
              'assets/images/factory_bg.png',
              fit: BoxFit.cover,
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: Get.height * 0.3),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              gradient: LinearGradient(
                colors: [
                  Color(0xFF9A9B9D),
                  Color(0xFFECEFE3),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(),
                // Title and subtitle
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      'TOOL \nMONITORING \nSYSTEM',
                      style: AppTextStyles.h1.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 36,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Select your role to continue',
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 32),
                // OEM Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Obx(() {
                    final isLoading = authController.isLoading.value;
                    return CustomButton(
                      text: 'Login as OEM',
                      isLoading: isLoading,
                      onPressed: isLoading
                          ? null
                          : () {
                              // Use a demo email containing "oem" so that
                              // AuthRemoteDataSource can infer the user type.
                              authController.login('oem@demo.com', 'demo123');
                            },
                      color: AppColors.primary,
                      textStyle: AppTextStyles.bodyLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                // Supplier Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Obx(() {
                    final isLoading = authController.isLoading.value;
                    return CustomButton(
                      text: 'Login as Supplier',
                      isLoading: isLoading,
                      onPressed: isLoading
                          ? null
                          : () {
                              // Use a demo email containing "supplier" so that
                              // AuthRemoteDataSource can infer the user type.
                              authController.login('supplier@demo.com', 'demo123');
                            },
                      // Use a lighter variant of the primary colour for
                      // differentiation between the two buttons.  There is
                      // no dedicated secondary colour in the theme, so we
                      // reuse primaryLight.
                      color: AppColors.primaryLight,
                      textStyle: AppTextStyles.bodyLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }),
                ),
                const Spacer(flex: 2),
                const PoweredByWidget(),
                const SizedBox(height: 10),
                // Version label
                Text(
                  'Version 1.0.0',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
