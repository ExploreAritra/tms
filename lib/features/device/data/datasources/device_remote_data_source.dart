import 'dart:async';
import 'package:wifi_iot/wifi_iot.dart';

import '../../../../app/utils/constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/device_model.dart';

abstract class DeviceRemoteDataSource {
  Future<DeviceModel> addDevice(String deviceId, String name);
  Future<DeviceModel> pairDevice(String deviceId, String ssid, String password);
  Future<void> resetDevice(String deviceId);
  Future<List<DeviceModel>> getDevices();
  Future<DeviceModel> getDeviceDetail(String deviceId);
  Future<List<String>> scanWifi();
}

class DeviceRemoteDataSourceImpl implements DeviceRemoteDataSource {
  final ApiClient apiClient;

  /// In-memory list used to hold devices when operating in demo mode.
  /// This allows the UI to add, pair and reset devices without
  /// requiring a backend.  Each instance of this class maintains its
  /// own list, but because the injection registers it as a singleton
  /// (`permanent: true`) the same instance will be reused across the
  /// app lifecycle.
  final List<DeviceModel> _demoDevices = [];

  DeviceRemoteDataSourceImpl(this.apiClient);

  @override
  Future<DeviceModel> addDevice(String deviceId, String name) async {
    // In demo mode we ignore any API calls and simply create a new
    // device locally.  A small delay is added to simulate network
    // latency.  Each newly created device uses the provided deviceId
    // and friendly name, and is marked as offline until paired.
    await Future.delayed(const Duration(seconds: 1));
    final device = DeviceModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      deviceId: deviceId,
      status: AppConstants.STATUS_OFFLINE,
      addedAt: DateTime.now(),
      lastOnline: null,
      metadata: const {},
    );
    _demoDevices.add(device);
    return device;
  }

  @override
  Future<DeviceModel> pairDevice(
    String deviceId,
    String ssid,
    String password,
  ) async {
    // Simulate the time taken to pair the device over WiFi.  During
    // pairing the device transitions to an online state and stores
    // metadata about the WiFi network it was paired with.
    await Future.delayed(const Duration(seconds: 2));
    // Find the device in the demo list.  If it doesn't exist we
    // create a placeholder entry to pair.
    final index = _demoDevices.indexWhere((d) => d.deviceId == deviceId);
    final existing = index >= 0 ? _demoDevices[index] : null;
    final pairedDevice = DeviceModel(
      id: existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: existing?.name ?? 'Unnamed Device',
      deviceId: deviceId,
      status: AppConstants.STATUS_ONLINE,
      ipAddress: '192.168.4.2',
      macAddress: '02:00:00:00:00:01',
      lastOnline: DateTime.now(),
      addedAt: existing?.addedAt ?? DateTime.now(),
      metadata: {
        'ssid': ssid,
      },
    );
    if (existing != null) {
      _demoDevices[index] = pairedDevice;
    } else {
      _demoDevices.add(pairedDevice);
    }
    return pairedDevice;
  }

  @override
  Future<void> resetDevice(String deviceId) async {
    // Resetting a device sets its status back to offline and clears any
    // connection information.  For the demo we simply update the
    // in-memory list after a short delay.
    await Future.delayed(const Duration(seconds: 1));
    final index = _demoDevices.indexWhere((d) => d.deviceId == deviceId);
    if (index >= 0) {
      final d = _demoDevices[index];
      _demoDevices[index] = DeviceModel(
        id: d.id,
        name: d.name,
        deviceId: d.deviceId,
        status: AppConstants.STATUS_OFFLINE,
        ipAddress: null,
        macAddress: null,
        lastOnline: null,
        addedAt: d.addedAt,
        metadata: d.metadata,
      );
    }
  }

  @override
  Future<List<DeviceModel>> getDevices() async {
    // Return the locally stored devices.  A small delay is added to
    // simulate fetching data from a remote server.
    await Future.delayed(const Duration(milliseconds: 500));
    return List<DeviceModel>.from(_demoDevices);
  }

  @override
  Future<DeviceModel> getDeviceDetail(String deviceId) async {
    // Fetch a specific device from the local list.  Throws a
    // `DeviceException` if the device cannot be found.  A delay is
    // added to simulate an API call.
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      return _demoDevices.firstWhere((d) => d.deviceId == deviceId);
    } catch (e) {
      throw DeviceException('Device not found');
    }
  }

  @override
  Future<List<String>> scanWifi() async {
    // For the demo we avoid using the actual WiFi API and instead
    // return a hardcoded list of network names.  This method is used
    // when pairing a device, and displaying some options gives the
    // impression of scanning for available networks.  A delay
    // simulates the scanning process.
    await Future.delayed(const Duration(seconds: 1));
    return [
      'Factory_WiFi_5G',
      'Office_Network',
      'Production_Line_01',
      'Guest_Network',
      'IoT_Devices',
    ];
  }
}
