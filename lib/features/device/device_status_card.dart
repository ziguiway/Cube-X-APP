import 'package:flutter/material.dart';

import '../../domain/models/device_status.dart';

class DeviceStatusCard extends StatelessWidget {
  const DeviceStatusCard({super.key, required this.status});

  final DeviceStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('设备状态', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            _row(Icons.bluetooth, '蓝牙', status.bleLabel),
            _row(Icons.wifi, 'WiFi', status.wifiLabel),
            _row(Icons.dashboard, '当前页面', status.pageLabel),
            _row(Icons.memory, '运行状态', status.stateLabel),
            if (status.configSubLabel != null)
              _row(Icons.settings, '配网', status.configSubLabel!),
          ],
        ),
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          SizedBox(width: 72, child: Text(label)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
