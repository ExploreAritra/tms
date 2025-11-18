import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../app/utils/constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/device_model.dart';

abstract class DeviceLocalDataSource {
  Future<List<DeviceModel>> getCachedDevices();
  Future<void> cacheDevices(List<DeviceModel> devices);
  Future<void> clearCache();
}

class DeviceLocalDataSourceImpl implements DeviceLocalDataSource {
  final SharedPreferences sharedPreferences;

  DeviceLocalDataSourceImpl(this.sharedPreferences);

  @override
  Future<List<DeviceModel>> getCachedDevices() async {
    final jsonString = sharedPreferences.getString(AppConstants.KEY_DEVICES);
    if (jsonString != null) {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => DeviceModel.fromJson(json)).toList();
    } else {
      throw CacheException('No cached devices found');
    }
  }

  @override
  Future<void> cacheDevices(List<DeviceModel> devices) async {
    final jsonList = devices.map((device) => device.toJson()).toList();
    await sharedPreferences.setString(
      AppConstants.KEY_DEVICES,
      json.encode(jsonList),
    );
  }

  @override
  Future<void> clearCache() async {
    await sharedPreferences.remove(AppConstants.KEY_DEVICES);
  }
}
