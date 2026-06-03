# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Cube-X is a Flutter companion app for an ESP32-C3 robot. It communicates over BLE to provision WiFi, query device status, switch OLED pages, control motors, and manage facial expressions. The app targets both Android (SDK 21+) and iOS.

## Build & Run Commands

```bash
flutter pub get                    # Install dependencies
flutter run                        # Run on connected device/emulator
flutter run -d <device_id>         # Run on specific device
flutter build apk                  # Build Android APK
flutter build ios                  # Build iOS (requires Xcode)
flutter test                       # Run all tests
flutter test test/ble_command_test.dart  # Run single test file
dart analyze                       # Static analysis
dart format .                      # Format all Dart files
dart format --set-exit-if-changed .  # CI: fail if unformatted
```

## Architecture

### Layer Structure

```
lib/
├── main.dart              # Entry: initializes DevicePairingStore, wraps with ProviderScope
├── app.dart               # MaterialApp.router with AppTheme
├── router.dart            # GoRouter routes + ScaffoldWithNav shell
├── providers.dart         # Barrel export for core providers
├── core/
│   ├── ble/               # BleClient (low-level GATT), BleCommand (protocol), BleConstants (UUIDs, timeouts)
│   ├── connection/        # ConnectionNotifier (auto-reconnect state machine), AppConnectionState
│   ├── permissions/       # BlePermissions (platform-specific request flow)
│   ├── providers/         # Riverpod providers: bleClientProvider, deviceRepositoryProvider, devicePairingStoreProvider
│   └── storage/           # DevicePairingStore (SharedPreferences persistence)
├── data/
│   └── cube_device_repository.dart  # Implements DeviceRepository, delegates to BleClient
├── domain/
│   ├── models/            # BleResponse (sealed), DeviceStatus, WifiStatus, WifiAp, CarouselConfig, etc.
│   └── repositories/
│       └── device_repository.dart   # Abstract interface
├── design/                # AppTheme, colors, typography, decorations, shared widgets
└── features/
    ├── connection/        # BootstrapPage, ScanStepPage, WifiStepPage, ReconnectPage, ConnectionBanner
    ├── home/              # HomePage with device snapshot cards
    ├── remote/            # RemotePage with D-pad motor control
    ├── expression/        # ExpressionPage with mood selector and eye preview
    ├── settings/          # SettingsPage with carousel config
    ├── provision/         # WiFi provision flow pages
    ├── scan/              # ScanPage
    └── device/            # DeviceHomePage, DeviceStatusCard
```

### Key Patterns

- **State management**: Riverpod (`ProviderScope` in `main.dart`). Providers in `core/providers/`. `ConnectionNotifier` is a `Notifier<AppConnectionState>` managing BLE reconnect lifecycle.
- **Navigation**: GoRouter with a `ShellRoute` for bottom-nav pages (Home, Remote, Expression, Settings). Pre-shell routes (`/start`, `/connect`, `/reconnect`, `/wifi-setup`) are full-screen onboarding/connection flows.
- **BLE protocol**: UTF-8 text commands over a single GATT characteristic with Notify. Commands are serialized through `_commandChain` in `BleClient` to prevent concurrent writes. Responses are parsed into the sealed `BleResponse` hierarchy (`BleOk`, `BleFail`, `BleData`).
- **Repository pattern**: `DeviceRepository` abstract interface in domain, `CubeDeviceRepository` in data layer. All BLE operations go through the repository.
- **Device pairing persistence**: `DevicePairingStore` uses `SharedPreferences` to store `deviceId`, `deviceName`, `isPaired`, `lastSsid`. Initialized in `main()` and injected via `overrideWithValue`.

### BLE Protocol

All commands and responses are UTF-8 text. See `docs/ble-protocol.md` for the full spec. Key points:
- Service UUID: `4fafc201-1fb5-459e-8fcc-c5c9c331914b`
- Characteristic UUID: `beb5483e-36e1-4688-b7f5-ea07361b26a8`
- Must subscribe to Notify before writing commands
- Response prefixes: `OK`, `FAIL:`, `DATA:`
- Device name prefix: `Cube-X`
- `SCAN_WIFI` is a two-response sequence (first `OK:scanning`, then `DATA:...`)

### Connection Lifecycle

1. `BootstrapPage` checks permissions and pairing state
2. If paired: `ConnectionNotifier.reconnectPairedDevice()` attempts direct-connect by cached `remoteId`, then falls back to scan, with exponential backoff
3. If unpaired: navigates to `/connect` for manual scan
4. After connect: `performHandshake()` waits for `DATA:mode=...` push, falls back to `STATUS` command
5. `attachLinkMonitoring()` watches GATT disconnect events for auto-reconnect
6. `ConnectionBanner` at top of shell shows reconnect status

### Platform Differences

- **iOS**: BLE scan relies on advertisement data (`advName`) since `platformName` is often empty. Requires `NSBluetoothAlwaysUsageDescription` in Info.plist. No location permission needed.
- **Android**: Requires `BLUETOOTH_SCAN` + `BLUETOOTH_CONNECT` (Android 12+). Android 11 and below also need `ACCESS_FINE_LOCATION` for BLE scanning. `neverForLocation` flag set on scan permission.

## Testing

Tests live in `test/`. The project uses `flutter_test` with hand-written fakes (see `test/fake_device_repository.dart`). No code generation for mocks.

```bash
flutter test                           # All tests
flutter test test/core/ble_client_test.dart  # Single file
flutter test --coverage                # With coverage
```
