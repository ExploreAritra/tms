import 'package:connectivity_plus/connectivity_plus.dart';

abstract class NetworkInfo {
  Future<bool> get isConnected;
  Stream<ConnectivityResult> get onConnectivityChanged;
}

class NetworkInfoImpl implements NetworkInfo {
  final Connectivity connectivity;

  NetworkInfoImpl(this.connectivity);

  @override
  Future<bool> get isConnected async {
    // Always report as connected when running in demo/offline mode.  The
    // application requires network connectivity to determine whether it
    // should call remote data sources.  In a production environment
    // this would check the actual device connectivity using the
    // `connectivity_plus` package.  However, for demo purposes we
    // return `true` so that the repositories will invoke the remote data
    // sources (which are stubbed out to provide fake data) even when
    // there is no internet access.  Without this override the
    // repositories would immediately return a `NetworkFailure` and the
    // UI would show an error state.
    return true;
  }

  @override
  Stream<ConnectivityResult> get onConnectivityChanged {
    return connectivity.onConnectivityChanged;
  }
}
