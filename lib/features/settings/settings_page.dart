import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const String protocolVersion = '1.0';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        children: const [
          ListTile(
            title: Text('协议版本'),
            subtitle: Text(protocolVersion),
          ),
          ListTile(
            title: Text('关于'),
            subtitle: Text(
              'Cube-X 配套 App\n'
              '通过 BLE 配网并远程切换 OLED 页面。\n'
              '行情币种、轮播顺序等需在固件 app_config.h / page_carousel.h 中修改。',
            ),
          ),
          Divider(),
          ListTile(
            title: Text('BLE 服务 UUID'),
            subtitle: Text('4fafc201-1fb5-459e-8fcc-c5c9c331914b'),
          ),
          ListTile(
            title: Text('特征值 UUID'),
            subtitle: Text('beb5483e-36e1-4688-b7f5-ea07361b26a8'),
          ),
        ],
      ),
    );
  }
}
