import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/analytics.dart';

abstract class AnalyticsRepository {
  Future<Either<Failure, Analytics>> getAnalytics(
    String deviceId,
    DateTime startDate,
    DateTime endDate,
  );
}
