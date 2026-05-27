# Cube-X BLE 协议

与固件仓 Cube-X 对齐，源文件：

- `src/hardware/bluetooth.h` — UUID
- `src/service/bluetooth_service.h` — 命令枚举
- `src/config/app_config.h` — page_id

## GATT

| 项 | UUID |
|----|------|
| Service | `4fafc201-1fb5-459e-8fcc-c5c9c331914b` |
| Characteristic | `beb5483e-36e1-4688-b7f5-ea07361b26a8` |
| 属性 | READ, WRITE, NOTIFY |

- 手机 **WRITE** UTF-8 命令字符串
- 设备 **NOTIFY** 响应，最大 128 字节

广播名默认：`Cube-X`

## 命令格式

```
COMMAND
COMMAND:param1,param2
```

命令名大小写不敏感。参数以**第一个逗号**分隔 param1 与 param2。

## 已实现命令（App v1 使用）

| 命令 | 参数 | 响应示例 |
|------|------|----------|
| `SCAN_WIFI` | 无 | `DATA:MyHome,-45\|Guest,-70` |
| `SET_WIFI` | `ssid,password` | `OK` / `FAIL:reason` |
| `GET_WIFI` | 无 | `DATA:connected,192.168.1.10` / `DATA:disconnected` |
| `PAGE` | `page_id` | `OK` / `FAIL:page switch failed` |

### page_id

| id | 页面 |
|----|------|
| 0 | 时钟 |
| 1 | 加密货币 |
| 2 | 天气 |
| 3 | 行情 |

## 响应格式

| 前缀 | 含义 |
|------|------|
| `OK` | 成功 |
| `FAIL:reason` | 失败 |
| `DATA:payload` | 数据载荷 |

## 配网流程

1. 连接 BLE，订阅 NOTIFY
2. `SCAN_WIFI` → 解析 `DATA` 中 `ssid,rssi|...`，最多 5 条
3. `SET_WIFI:ssid,password` → 等待 `OK`
4. 每 2s 发 `GET_WIFI`，直到 `DATA:connected,<ip>` 或超时约 20s

## 限制

- SSID/密码勿含逗号
- `STATUS`、电机命令等固件未接线，App 不依赖

## 变更记录

| 版本 | 说明 |
|------|------|
| 1.0 | 初版，配网 + PAGE 0–3 |

## STATUS（设备全量状态）

请求：`STATUS`  
响应：`DATA:bt,wifi,ip,page,stateId[,configSub]`

| 字段 | 说明 |
|------|------|
| bt | `1` 有 App 连接 BLE，`0` 无 |
| wifi | `disconnected` / `connecting` / `connected` / `failed` |
| ip | 已连接时 IP，否则空 |
| page | 当前 OLED 页 0–3，非内容页为 `-1` |
| stateId | 状态机 StateId |
| configSub | 仅配网态：0 等凭据，1 成功，2 失败 |

示例：`DATA:1,connected,192.168.1.10,3,6`

## PAGE 成功响应

`OK:3` 表示已切换到 page_id 3。
