class Validators {
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }

    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }

    return null;
  }

  static String? required(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? deviceId(String? value) {
    if (value == null || value.isEmpty) {
      return 'Device ID is required';
    }

    if (value.length < 8) {
      return 'Device ID must be at least 8 characters';
    }

    return null;
  }

  static String? wifiPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'WiFi password is required';
    }

    if (value.length < 8) {
      return 'WiFi password must be at least 8 characters';
    }

    return null;
  }
}
