import 'package:equatable/equatable.dart';

/// Base class for all domain-level failures.
/// Every Failure contains a human-readable message for UI/logging.
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

/// ----------------------------
/// General application failures
/// ----------------------------

class ServerFailure extends Failure {
  const ServerFailure([String message = 'Server error occurred']) : super(message);
}

class CacheFailure extends Failure {
  const CacheFailure([String message = 'Cache error occurred']) : super(message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([String message = 'No internet connection']) : super(message);
}

class AuthFailure extends Failure {
  const AuthFailure([String message = 'Authentication failed']) : super(message);
}

class ValidationFailure extends Failure {
  const ValidationFailure([String message = 'Validation failed']) : super(message);
}

class DeviceFailure extends Failure {
  const DeviceFailure([String message = 'Device error occurred']) : super(message);
}

class WifiFailure extends Failure {
  const WifiFailure([String message = 'WiFi connection failed']) : super(message);
}

/// ----------------------------
/// BLE & permission related failures
/// ----------------------------

/// Bluetooth Low Energy (BLE) related failures.
class BleFailure extends Failure {
  const BleFailure([String message = 'BLE operation failed']) : super(message);
}

/// Missing or denied runtime permissions (Bluetooth, Location, etc.).
class PermissionFailure extends Failure {
  const PermissionFailure([String message = 'Required permission not granted']) : super(message);
}

/// Operation exceeded expected time limit.
class TimeoutFailure extends Failure {
  const TimeoutFailure([String message = 'Operation timed out']) : super(message);
}

/// Any unexpected or unclassified error.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure([String message = 'An unexpected error occurred']) : super(message);
}
