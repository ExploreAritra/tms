// core/error/exceptions.dart

/// Thrown when the server returns a non-success response or invalid payload.
class ServerException implements Exception {
  final String message;
  const ServerException([this.message = 'Server error occurred']);

  @override
  String toString() => 'ServerException: $message';
}

/// Thrown when reading/writing local cache fails.
class CacheException implements Exception {
  final String message;
  const CacheException([this.message = 'Cache error occurred']);

  @override
  String toString() => 'CacheException: $message';
}

/// Thrown when there is no internet or the network is unavailable.
class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = 'No internet connection']);

  @override
  String toString() => 'NetworkException: $message';
}

/// Thrown when authentication fails (invalid creds, expired session, etc.).
class AuthException implements Exception {
  final String message;
  const AuthException([this.message = 'Authentication failed']);

  @override
  String toString() => 'AuthException: $message';
}

/// Thrown when request validation fails (bad input before hitting server).
class ValidationException implements Exception {
  final String message;
  const ValidationException([this.message = 'Validation failed']);

  @override
  String toString() => 'ValidationException: $message';
}

/// Generic device-side error (e.g., device not ready).
class DeviceException implements Exception {
  final String message;
  const DeviceException([this.message = 'Device error occurred']);

  @override
  String toString() => 'DeviceException: $message';
}

/// Wi-Fi specific error (e.g., failed to provision).
class WifiException implements Exception {
  final String message;
  const WifiException([this.message = 'WiFi connection failed']);

  @override
  String toString() => 'WifiException: $message';
}

/// Missing runtime permission(s) (location, bluetooth, etc.).
class PermissionException implements Exception {
  final String message;
  const PermissionException([this.message = 'Required permission not granted']);

  @override
  String toString() => 'PermissionException: $message';
}

/// BLE-specific errors (GATT failure, characteristic not found, etc.).
class BleException implements Exception {
  final String message;
  const BleException([this.message = 'BLE operation failed']);

  @override
  String toString() => 'BleException: $message';
}
