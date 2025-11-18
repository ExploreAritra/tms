import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/analytics.dart';
import '../repositories/analytics_repository.dart';

class GetAnalyticsUseCase implements UseCase<Analytics, AnalyticsParams> {
  final AnalyticsRepository repository;

  GetAnalyticsUseCase(this.repository);

  @override
  Future<Either<Failure, Analytics>> call(AnalyticsParams params) async {
    return await repository.getAnalytics(
      params.deviceId,
      params.startDate,
      params.endDate,
    );
  }
}

class AnalyticsParams {
  final String deviceId;
  final DateTime startDate;
  final DateTime endDate;

  AnalyticsParams({
    required this.deviceId,
    required this.startDate,
    required this.endDate,
  });
}
