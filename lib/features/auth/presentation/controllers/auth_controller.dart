import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/utils/helpers.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/get_cached_user_usecase.dart';
import '../../domain/usecases/is_device_added.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';

class AuthController extends GetxController {
  final LoginUseCase _loginUseCase = Get.find();
  final LogoutUseCase _logoutUseCase = Get.find();
  final GetCachedUserUseCase getCachedUserUseCase = Get.find();
  final IsDeviceAdded isDeviceAddedUseCase = Get.find();

  final Rx<User?> currentUser = Rx<User?>(null);
  final RxBool isLoading = false.obs;
  final RxBool obscurePassword = true.obs;

  @override
  void onInit() {
    super.onInit();
  }

  Future<void> checkAuthStatus() async {
    final result = await getCachedUserUseCase(NoParams());
    result.fold(
      (failure) {
        // User not logged in
        Get.offAllNamed(AppRoutes.WELCOME);
      },
      (user) {
        currentUser.value = user;
        // When a cached user is found, navigate directly to BLE device scanning.
        Get.offAllNamed(AppRoutes.BLE_DEVICES);
      },
    );
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> login(String email, String password) async {
    isLoading.value = true;

    final result = await _loginUseCase(
      LoginParams(email: email, password: password),
    );

    result.fold(
      (failure) {
        isLoading.value = false;
        Helpers.showSnackBar(failure.message, isError: true);
      },
      (user) {
        isLoading.value = false;
        currentUser.value = user;
        Helpers.showSnackBar('Login successful!');
        // After a successful login, begin the BLE pairing flow by
        // navigating to the BLE devices page instead of the legacy
        // add‑device page.
        Get.offAllNamed(AppRoutes.ADD_DEVICE);
      },
    );
  }

  Future<void> logout() async {
    Get.dialog(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              Helpers.showLoadingDialog();

              final result = await _logoutUseCase(NoParams());

              result.fold(
                (failure) {
                  Helpers.hideLoadingDialog();
                  Helpers.showSnackBar(failure.message, isError: true);
                },
                (_) {
                  Helpers.hideLoadingDialog();
                  currentUser.value = null;
                  Get.offAllNamed(AppRoutes.WELCOME);
                },
              );
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
