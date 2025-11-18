import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/widgets/custom_button.dart';
import '../../domain/entities/ble_device.dart';
import '../controllers/ble_scan_controller.dart';

class BleDevicesPage extends StatefulWidget {
  const BleDevicesPage({super.key});

  @override
  State<BleDevicesPage> createState() => _BleDevicesPageState();
}

class _BleDevicesPageState extends State<BleDevicesPage> {
  final BleScanController _c = Get.find<BleScanController>();

  @override
  void initState() {
    super.initState();
    // If BT already on, start scan
    if (_c.adapterState.value == BluetoothAdapterState.on) {
      _c.startScan();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Connect via Bluetooth', style: AppTextStyles.h3)),
      body: Obx(() {
        final state = _c.adapterState.value;
        if (state != BluetoothAdapterState.on) {
          // No overlay when BT is off—just show enable prompt.
          return _EnableBluetooth(onEnable: _c.enableBluetooth);
        }

        // NOTE: Children of CustomScrollView must be Slivers.
        final advertised = _c.advertised.toList();
        final paired = _c.paired.toList();

        final content = CustomScrollView(
          slivers: [
            const _SectionHeader(title: 'Nearby devices'),
            _DeviceSliverList(
              items: advertised,
              emptyText: _c.isScanning.isTrue ? 'Scanning…' : 'No devices found yet',
              onTap: _c.onTapAdvertised,
            ),
            const _SectionHeader(title: 'Already paired'),
            _DeviceSliverList(
              items: paired,
              emptyText: 'No paired devices',
              onTap: _c.onTapPaired,
            ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
          ],
        );

        // Overlay loader to block interactions when connecting.
        return Stack(
          children: [
            content,
            if (_c.isConnecting.value) ...[
              const ModalBarrier(dismissible: false, color: Colors.black38),
              const Center(child: CircularProgressIndicator()),
            ],
          ],
        );
      }),
      bottomNavigationBar: Obx(() => Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: _c.isScanning.isTrue ? 'Scanning…' : 'Scan for devices',
                    // Disable scan while scanning OR connecting.
                    onPressed: (_c.isScanning.isTrue || _c.isConnecting.isTrue) ? null : _c.startScan,
                  ),
                ),
              ],
            ),
          )),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Text(title, style: AppTextStyles.h4),
      ),
    );
  }
}

class _DeviceSliverList extends StatelessWidget {
  final List<BleDevice> items;
  final void Function(BleDevice) onTap;
  final String emptyText;

  const _DeviceSliverList({
    required this.items,
    required this.onTap,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Text(emptyText, style: AppTextStyles.bodyMedium),
        ),
      );
    }

    // Use SliverList with a delegate.
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final d = items[index];
          return ListTile(
            enabled: true,
            leading: const Icon(Icons.bluetooth, color: AppColors.primary),
            title: Text(d.name.isEmpty ? d.id : d.name),
            subtitle: d.name.isEmpty ? null : Text(d.id),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onTap(d),
          );
        },
        childCount: items.length,
      ),
    );
  }
}

class _EnableBluetooth extends StatelessWidget {
  final VoidCallback onEnable;
  const _EnableBluetooth({required this.onEnable});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bluetooth_disabled, size: 56, color: AppColors.primary),
            const SizedBox(height: 12),
            Text('Bluetooth is off', style: AppTextStyles.h4),
            const SizedBox(height: 6),
            Text(
              'Enable Bluetooth to scan for your device',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            CustomButton(text: 'Enable Bluetooth', onPressed: onEnable),
          ],
        ),
      ),
    );
  }
}
