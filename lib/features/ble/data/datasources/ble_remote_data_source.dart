import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../../../core/error/exceptions.dart';
import '../models/ble_device_model.dart';

/// Abstract definition of a data source for Bluetooth Low Energy operations.
abstract class BleRemoteDataSource {
  /// Emits discovered devices during an active scan.
  Stream<List<BleDeviceModel>> scanDevices();

  /// Connect to device by id (MAC on Android, UUID on iOS). Also performs
  /// bonding on Android if required, which will trigger the system pairing
  /// dialog (PIN/passkey).
  Future<void> connect(String deviceId);

  /// Send Wi-Fi credentials to the connected device, waiting for a response.
  Future<void> sendWifiCredentials(
    String deviceId,
    String ssid,
    String password,
  );

  /// Returns Android bonded devices (paired). iOS will return an empty list.
  Future<List<BleDeviceModel>> bondedDevices();
}

class BleRemoteDataSourceImpl implements BleRemoteDataSource {
  final FlutterBluePlus _fbp;

  BleRemoteDataSourceImpl(this._fbp);

  // Update these UUIDs to match your firmware
  static const String _serviceUuid = '6E400001-B5A3-F393-E0A9-E50E24DCCA9E';
  static const String _credentialsCharacteristicUuid = '6E400002-B5A3-F393-E0A9-E50E24DCCA9E'; // RX (write)
  static const String _responseCharacteristicUuid = '6E400003-B5A3-F393-E0A9-E50E24DCCA9E'; // TX (notify/read)

  final Map<String, ScanResult> _latest = {};
  StreamSubscription<List<ScanResult>>? _scanSub;

  BluetoothDevice? _connected;

  @override
  Stream<List<BleDeviceModel>> scanDevices() {
    final controller = StreamController<List<BleDeviceModel>>.broadcast();

    Future<void> emitNow() async {
      final list = _latest.values
          .map((e) => BleDeviceModel(
                id: e.device.remoteId.str,
                name: e.advertisementData.advName ?? e.device.platformName ?? '',
                rssi: e.rssi,
              ))
          .toList();

      // sort by RSSI desc then name then id
      list.sort((a, b) {
        if (a.rssi != b.rssi) return b.rssi.compareTo(a.rssi);
        final nc = a.name.compareTo(b.name);
        if (nc != 0) return nc;
        return a.id.compareTo(b.id);
      });
      controller.add(list);
    }

    // stop previous
    _scanSub?.cancel();
    _latest.clear();

    // listen to results (batched)
    _scanSub = FlutterBluePlus.onScanResults.listen((results) {
      for (final r in results) {
        _latest[r.device.remoteId.str] = r;
      }
      emitNow();
    });

    // start scan (continuous). Do not pass a zero-second timeout; omit it.
    FlutterBluePlus.startScan(
      androidUsesFineLocation: true,
    );

    controller.onCancel = () async {
      await _scanSub?.cancel();
      _scanSub = null;
      try {
        await FlutterBluePlus.stopScan();
      } catch (_) {}
    };

    return controller.stream;
  }

  @override
  Future<void> connect(String deviceId) async {
    try {
      if (FlutterBluePlus.isScanningNow) {
        await FlutterBluePlus.stopScan();
      }
      final device = BluetoothDevice.fromId(deviceId);
      await device.connect(timeout: const Duration(seconds: 15), license: License.free);
      _connected = device;

      if (Platform.isAndroid) {
        try {
          await device.createBond();
        } catch (_) {}
      }

      await device.discoverServices();

      final respChar = await _findChar(device, _serviceUuid, _responseCharacteristicUuid);
      try {
        final already = respChar.isNotifying; // ✅ FIXED
        if (!already) {
          await respChar.setNotifyValue(true);
        }
      } catch (_) {}
    } on FlutterBluePlusException catch (e) {
      throw BleException(e.toString());
    } on TimeoutException {
      throw TimeoutException('connect timeout');
    } catch (e) {
      throw BleException(e.toString());
    }
  }

  @override
  Future<void> sendWifiCredentials(String deviceId, String ssid, String password) async {
    final device = _connected ?? BluetoothDevice.fromId(deviceId);
    try {
      final rx = await _findChar(device, _serviceUuid, _credentialsCharacteristicUuid);
      final tx = await _findChar(device, _serviceUuid, _responseCharacteristicUuid);

      // ✅ FIXED: .isNotifying is bool, not Stream<bool>
      try {
        final already = tx.isNotifying;
        if (!already) {
          await tx.setNotifyValue(true);
        }
      } catch (_) {}

      final completer = Completer<void>();

      bool _handlePayload(List<int> value) {
        try {
          final str = utf8.decode(value, allowMalformed: true).trim();
          if (str.isEmpty) return false;
          final lower = str.toLowerCase();
          if (lower == 'ok' || lower == 'success' || lower.contains('wifi ok') || lower.contains('credentials ok')) return true;

          final dynamic o = jsonDecode(str);
          if (o is Map<String, dynamic>) {
            final status = (o['status'] ?? '').toString().toLowerCase();
            if (status == 'success') return true;
            if (status == 'error') throw BleException(o['message']?.toString() ?? 'Error');
          }
        } catch (_) {}
        return false;
      }

      late final StreamSubscription<List<int>> sub;
      sub = tx.onValueReceived.listen((value) {
        if (!completer.isCompleted && _handlePayload(value)) {
          completer.complete();
        }
      });

      final payload = jsonEncode({"ssid": ssid, "password": password});
      await rx.write(utf8.encode(payload), withoutResponse: false);

      Future<void>(() async {
        try {
          await Future.delayed(const Duration(milliseconds: 300));
          if (!completer.isCompleted) {
            final readVal = await tx.read();
            if (_handlePayload(readVal) && !completer.isCompleted) {
              completer.complete();
            }
          }
        } catch (_) {}
      });

      try {
        await completer.future.timeout(const Duration(seconds: 10));
      } on TimeoutException {
        throw TimeoutException('send credentials timeout');
      } finally {
        await sub.cancel();
      }
    } on BleException {
      rethrow;
    } on FlutterBluePlusException catch (e) {
      final msg = e.toString();
      if (msg.toLowerCase().contains('authentication')) {
        throw const BleException('Authentication required (pair/bond)');
      }
      throw BleException(msg);
    } on TimeoutException {
      throw TimeoutException('send credentials timeout');
    } catch (e) {
      throw BleException(e.toString());
    }
  }

  @override
  Future<List<BleDeviceModel>> bondedDevices() async {
    if (!Platform.isAndroid) return const [];
    try {
      final list = await FlutterBluePlus.bondedDevices;
      return list.map((d) => BleDeviceModel(id: d.remoteId.str, name: d.platformName, rssi: -200)).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<BluetoothCharacteristic> _findChar(
    BluetoothDevice device,
    String service,
    String char,
  ) async {
    // Ensure services are discovered and iterate fresh list
    final svcs = await device.discoverServices();
    for (final s in svcs) {
      if (s.uuid.str.toUpperCase() == service.toUpperCase()) {
        for (final c in s.characteristics) {
          if (c.uuid.str.toUpperCase() == char.toUpperCase()) {
            return c;
          }
        }
      }
    }
    throw BleException('Characteristic not found');
  }
}
