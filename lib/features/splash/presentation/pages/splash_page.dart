import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({Key? key}) : super(key: key);

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    await Future.delayed(const Duration(seconds: 2));
    final result = await authController.getCachedUserUseCase(NoParams());
    final isDeviceAdded = await authController.isDeviceAddedUseCase(NoParams());
    result.fold((failure) {
      Get.offAllNamed(AppRoutes.WELCOME);
    }, (user) {
      isDeviceAdded.fold(
        (failure) {
          Get.offAllNamed(AppRoutes.ADD_DEVICE);
        },
        (isAdded) {
          if (isAdded) {
            Get.offAllNamed(AppRoutes.DEVICE_DETAIL);
          } else {
            Get.offAllNamed(AppRoutes.ADD_DEVICE);
          }
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.precision_manufacturing, size: 90, color: Colors.white),
            const SizedBox(height: 24),
            Text('TMS', style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 52)),
            const SizedBox(height: 8),
            Text('Tool Monitoring System', style: AppTextStyles.h4.copyWith(color: Colors.white)),
            const SizedBox(height: 32),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
