# Cube-X App 实现指南（BLE / WiFi 回连）

面向 **移动端 App 仓库**（iOS / Android / Flutter）。固件协议细节见 [ble-protocol.md](ble-protocol.md)。

---

## 1. 核心原则

| 层级 | 职责 | App 要不要管 |
|------|------|-------------|
| **WiFi** | 凭据存设备 NVS，开机/断线自动连路由器 | 仅展示状态，日常不必重发密码 |
| **BLE** | 控制通道（遥控、配网、查状态） | 缓存设备 ID，自动回连 |
| **配网** | 一次性初始化 | 仅 `mode=setup` 时走配网向导 |

**配网做一次；杀 App 只重连 BLE，不重新配网。**

---

## 2. BLE 连接参数（写死）

| 项目 | 值 |
|------|-----|
| 广播名 | `Cube-X` |
| Service UUID | `4fafc201-1fb5-459e-8fcc-c5c9c331914b` |
| Characteristic UUID | `beb5483e-36e1-4688-b7f5-ea07361b26a8` |
| 属性 | Read、Write、**Notify** |
| 编码 | UTF-8 可打印 ASCII 文本 |
| 通信方向 | App **Write** 发命令；设备 **Notify** 回包 |

---

## 3. App 本地存储

首次收到 `DATA:mode=ready,...` 后持久化（`DevicePairingStore` / SharedPreferences）：

| 键 | 类型 | 说明 |
|----|------|------|
| `deviceId` | string | iOS: `CBPeripheral.identifier`；Android: MAC / remoteId |
| `deviceName` | string | 固定 `Cube-X` |
| `isPaired` | bool | `true` = 已完成配网 |
| `lastSsid` | string | 可选，仅 UI 展示 |

**不要**在 App 里存 WiFi 密码。

---

## 4. App 状态机与路由

| `mode` | `wifi` | 进入页面 |
|--------|--------|----------|
| `setup` | `none` / `failed` | 配网向导 `/wifi-setup` |
| `ready` | `connected` / `reconnecting` / `failed` | 控制主页（Shell） |

**禁止**：`mode=ready` 时跳全屏扫描 / 配网向导。

### 本仓库路由

| 路径 | 页面 |
|------|------|
| `/start` | 冷启动：`BootstrapPage`（回连或跳转） |
| `/connect` | 首次蓝牙扫描 |
| `/reconnect` | 已配对但连不上（手动重试） |
| `/wifi-setup` | WiFi 配网 |
| `/` … `/settings` | 控制主页 Shell |

---

## 5. 连接握手（每次连上必做）

1. `connect(deviceId)` 或 scan → connect  
2. `discoverServices`  
3. 找到 Characteristic `beb5483e-...`  
4. **订阅 Notify**  
5. 等待 ≤500ms 设备推送 `DATA:mode=...`，超时则 Write `STATUS`  
6. 解析 `mode` → 路由 UI  

实现：`CubeDeviceRepository.performHandshake()` + `ConnectionNotifier`。

### STATUS 示例

```
DATA:mode=ready,wifi=connected,ble=connected,ip=192.168.1.8,ssid=MyHome,page=2,carousel=rotate
DATA:mode=setup,wifi=none
```

---

## 6. 自动回连策略

### 冷启动（`isPaired=true`）

1. 缓存 `deviceId` 直连（1.5s）  
2. 扫描 `Cube-X` 5s → connect  
3. 退避 1s → 2s → 5s → 10s  
4. 失败 → `/reconnect`（**不清** `isPaired`）

实现：`ConnectionNotifier.reconnectPairedDevice()`。

### 运行中断连

- 顶栏「连接中…」（`ConnectionBanner`）  
- 后台持续回连；成功后收起顶栏  
- **不要**清 `isPaired`，**不要**跳 Discovery  

---

## 7. 配网流程（仅 `mode=setup`）

`SCAN_WIFI` → `SET_WIFI` → 等待 `mode=ready` → `markPaired()` → 进控制页。

---

## 8. 设置页

| 操作 | 命令 |
|------|------|
| 忘记设备 | 清本地缓存；可选 `CLEAR_WIFI` |
| 恢复出厂 | `FACTORY_RESET` + 清本地缓存 |

---

## 9. 自测清单

- [ ] 首次配网 → `mode=ready` → 存 `isPaired`  
- [ ] 杀 App 重开 → 回连 → **不进**配网向导  
- [ ] 控制中 BLE 断 → 自动回连 → `PAGE` 可用  
- [ ] 设备重启 → App 回连仍 `mode=ready`  
- [ ] `CLEAR_WIFI` → `mode=setup`  

---

## 10. 代码地图（本仓库）

| 模块 | 文件 |
|------|------|
| 本地存储 | `lib/core/storage/device_pairing_store.dart` |
| BLE 客户端 | `lib/core/ble/ble_client.dart` |
| 握手 / 命令 | `lib/data/cube_device_repository.dart` |
| 回连状态机 | `lib/core/connection/connection_notifier.dart` |
| 冷启动 | `lib/features/connection/bootstrap_page.dart` |
| 顶栏 | `lib/features/connection/connection_banner.dart` |
| STATUS 解析 | `lib/domain/models/device_status.dart` |
