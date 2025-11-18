import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tms_app/features/analytics/presentation/controllers/analytics_controller.dart';
import 'package:tms_app/features/device/presentation/controllers/device_controller.dart';
import 'package:tms_app/features/device/presentation/widgets/analytics_info_card.dart';

class DeviceDetailPage extends StatefulWidget {
  const DeviceDetailPage({super.key});

  @override
  State<DeviceDetailPage> createState() => _DeviceDetailPageState();
}

class _DeviceDetailPageState extends State<DeviceDetailPage> {
  final _deviceController = Get.find<DeviceController>();
  final _analyticsController = Get.put(AnalyticsController());

  @override
  void initState() {
    super.initState();
    _loadDeviceData();
  }

  void _loadDeviceData() {
    if (_deviceController.selectedDevice.value != null) {
      _analyticsController.loadAnalytics(
        _deviceController.selectedDevice.value!.deviceId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
          gradient: LinearGradient(
        colors: [
          Color(0xFF9A9B9D),
          Color(0xFFECEFE3),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      )),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('ANALYTICS'),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          leading: const BackButton(color: Colors.black),
        ),
        body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Obx(() {
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _buildDeviceInfo(_deviceController),
                const SizedBox(height: 12),
                _buildChartPlaceholder(),
                const SizedBox(height: 12),
                GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1,
                    ),
                    shrinkWrap: true,
                    itemCount: _deviceController.analyticsItems.length,
                    itemBuilder: (context, index) {
                      final item = _deviceController.analyticsItems[index];

                      if (item.hasCustomChild) {
                        return AnalyticsInfoCard(
                          title: item.title,
                          isStatusCard: item.isStatusCard,
                          customChild: item.customChild,
                        );
                      } else if (item.isStatusCard) {
                        return AnalyticsInfoCard(
                          title: item.title,
                          isStatusCard: true,
                          statusColor: Color(item.statusColor!),
                          statusIcon: item.statusIcon,
                        );
                      } else {
                        return AnalyticsInfoCard(
                          title: item.title,
                          value: item.value ?? '-',
                        );
                      }
                    })
              ]);
            })),
      ),
    );
  }

  Widget _buildDeviceInfo(DeviceController controller) {
    return Column(
      children: [
        _infoRow("Device ID :", controller.deviceId.value),
        _infoRow("Machine ID :", controller.machineId.value),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        "$label  $value",
        style: const TextStyle(color: Colors.white, fontSize: 15),
      ),
    );
  }

  Widget _buildChartPlaceholder() {
    return Container(
      height: 180,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: LineChart(
        LineChartData(
          lineBarsData: [
            LineChartBarData(spots: [
              FlSpot(0, 3),
              FlSpot(1, 2),
              FlSpot(2, 5),
              FlSpot(3, 4),
            ]),
          ],
        ),
      ),
    );
  }
}
