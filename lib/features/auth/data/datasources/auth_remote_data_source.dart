import 'dart:async';

import '../../../../app/utils/constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/login_request_model.dart';

abstract class AuthRemoteDataSource {
  Future<Map<String, dynamic>> login(LoginRequestModel request);
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSourceImpl(this.apiClient);

  @override
  Future<Map<String, dynamic>> login(LoginRequestModel request) async {
    // In demo mode we bypass the API call and return a fake user.  If
    // credentials are non-empty we assume a successful login and
    // populate a dummy user and token.  Otherwise we throw an
    // authentication exception.  A small delay is added to simulate
    // network latency.
    await Future.delayed(const Duration(seconds: 1));
    if (request.email.isNotEmpty && request.password.isNotEmpty) {
      // Return a fully populated user object to satisfy the
      // UserModel.fromJson constructor.  The keys here align with the
      // properties defined in the UserModel (id, email, name,
      // userType, companyName, phone, createdAt).  Without these
      // fields UserModel.fromJson would attempt to cast a null value
      // into a String, resulting in a runtime error such as
      // "type 'Null' is not a subtype of type 'String'".  See issue
      // reported by the user in the bug report.
      // Determine user type based on the email prefix so that different
      // roles can be demonstrated in the offline demo.  For example,
      // logging in with an email containing the word "supplier" will
      // mark the user as a supplier.  Otherwise the user is treated
      // as an OEM.
      final lowerEmail = request.email.toLowerCase();
      final userType = lowerEmail.contains('supplier')
          ? AppConstants.DEVICE_TYPE_SUPPLIER
          : AppConstants.DEVICE_TYPE_OEM;
      return {
        'user': {
          'id': '1',
          'name': 'Demo User',
          'email': request.email,
          'userType': userType,
          'companyName': 'Demo Company',
          'phone': '1234567890',
          'createdAt': DateTime.now().toIso8601String(),
        },
        'token': 'demo-token',
      };
    } else {
      // Mimic the behaviour of the real API by throwing an auth
      // exception when credentials are invalid.
      throw AuthException('Invalid email or password');
    }
  }

  @override
  Future<void> logout() async {
    // In demo mode logout is a no-op.  We still return a future to
    // maintain API compatibility and allow callers to await the
    // operation.
    await Future.delayed(const Duration(milliseconds: 200));
  }
}
