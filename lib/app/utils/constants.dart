class AppConstants {
  // API Endpoints
  static const String AUTH_LOGIN = '/auth/login';
  static const String AUTH_LOGOUT = '/auth/logout';
  static const String DEVICES = '/devices';
  static const String ANALYTICS = '/analytics';

  // AWS IoT
  static const String AWS_IOT_ENDPOINT = 'your-iot-endpoint.iot.region.amazonaws.com';
  static const String AWS_IOT_CLIENT_ID = 'tms-mobile-app';

  // Storage Keys
  static const String KEY_USER_TOKEN = 'user_token';
  static const String KEY_USER_DATA = 'user_data';
  static const String KEY_DEVICES = 'devices';
  static const String KEY_IS_LOGGED_IN = 'is_logged_in';
  static const String KEY_IS_DEVICE_ADDED = 'is_device_added';

  // Device Types
  static const String DEVICE_TYPE_OEM = 'OEM';
  static const String DEVICE_TYPE_SUPPLIER = 'SUPPLIER';

  // Device Status
  static const String STATUS_ONLINE = 'online';
  static const String STATUS_OFFLINE = 'offline';
  static const String STATUS_ALERT = 'alert';

  // WiFi
  static const int WIFI_SCAN_TIMEOUT = 10;
  static const int PAIRING_TIMEOUT = 30;

  // Analytics
  static const String ANALYTICS_TEMPERATURE = 'temperature';
  static const String ANALYTICS_SHOT_COUNT = 'shot_count';
  static const String ANALYTICS_CYCLE_TIME = 'cycle_time';
  static const String ANALYTICS_VIBRATION = 'vibration';
}
