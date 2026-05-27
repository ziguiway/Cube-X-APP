# Cube-X App

Cube-X ESP32-C3 配套 Android App：BLE 配网、WiFi 状态查询、远程切换 OLED 页面。

## 要求

- Flutter 3.24+
- Android SDK 21+

## 运行

```bash
cd cube_x_app
flutter pub get
flutter run
```

## 文档

- [BLE 协议](docs/ble-protocol.md)
- [真机测试清单](docs/android-test-checklist.md)

## 固件关联

协议与 [Cube-X](https://github.com/) 固件仓 `src/service/bluetooth_service.*` 保持一致。
