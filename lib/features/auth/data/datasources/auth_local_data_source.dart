import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../app/utils/constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<UserModel> getCachedUser();
  Future<void> cacheUser(UserModel user);
  Future<void> clearCache();
  Future<String?> getToken();
  Future<void> saveToken(String token);
  Future<bool> isLoggedIn();
  Future<bool> isDeviceAdded();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences sharedPreferences;

  AuthLocalDataSourceImpl(this.sharedPreferences);

  @override
  Future<UserModel> getCachedUser() async {
    final jsonString = sharedPreferences.getString(AppConstants.KEY_USER_DATA);
    if (jsonString != null) {
      return UserModel.fromJson(json.decode(jsonString));
    } else {
      throw CacheException('No cached user found');
    }
  }

  @override
  Future<void> cacheUser(UserModel user) async {
    await sharedPreferences.setString(
      AppConstants.KEY_USER_DATA,
      json.encode(user.toJson()),
    );
  }

  @override
  Future<void> clearCache() async {
    await sharedPreferences.remove(AppConstants.KEY_USER_DATA);
    await sharedPreferences.remove(AppConstants.KEY_USER_TOKEN);
    await sharedPreferences.setBool(AppConstants.KEY_IS_LOGGED_IN, false);
  }

  @override
  Future<String?> getToken() async {
    return sharedPreferences.getString(AppConstants.KEY_USER_TOKEN);
  }

  @override
  Future<void> saveToken(String token) async {
    await sharedPreferences.setString(AppConstants.KEY_USER_TOKEN, token);
    await sharedPreferences.setBool(AppConstants.KEY_IS_LOGGED_IN, true);
  }

  @override
  Future<bool> isLoggedIn() async {
    return sharedPreferences.getBool(AppConstants.KEY_IS_LOGGED_IN) ?? false;
  }

  @override
  Future<bool> isDeviceAdded() async {
    return sharedPreferences.getBool(AppConstants.KEY_IS_DEVICE_ADDED) ?? false;
  }
}
