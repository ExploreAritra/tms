import 'package:get/get.dart';

import '../../../../app/utils/helpers.dart';
import '../../domain/entities/analytics.dart';
import '../../domain/usecases/get_analytics_usecase.dart';

class AnalyticsController extends GetxController {
  final GetAnalyticsUseCase _getAnalyticsUseCase = Get.find();

  final Rx<Analytics?> currentAnalytics = Rx<Analytics?>(null);
  final RxBool isLoading = false.obs;
  final Rx<DateTime> startDate = DateTime.now().subtract(const Duration(days: 7)).obs;
  final Rx<DateTime> endDate = DateTime.now().obs;

  Future<void> loadAnalytics(String deviceId) async {
    isLoading.value = true;

    final result = await _getAnalyticsUseCase(
      AnalyticsParams(
        deviceId: deviceId,
        startDate: startDate.value,
        endDate: endDate.value,
      ),
    );

    result.fold(
      (failure) {
        isLoading.value = false;
        Helpers.showSnackBar(failure.message, isError: true);
      },
      (analytics) {
        isLoading.value = false;
        currentAnalytics.value = analytics;
      },
    );
  }

  void updateDateRange(DateTime start, DateTime end) {
    startDate.value = start;
    endDate.value = end;
  }
}
