# Cube-X BLE 通讯协议

本文档与固件 `BluetoothService`（`src/service/bluetooth_service.cpp`）行为一致。  
适用硬件：**ESP32-C3 Super Mini**，广播名 **`Cube-X`**。

---

## 1. 连接与特征

| 项目 | 值 |
|------|-----|
| 广播名 | `Cube-X` |
| Service UUID | `4fafc201-1fb5-459e-8fcc-c5c9c331914b` |
| Characteristic UUID | `beb5483e-36e1-4688-b7f5-ea07361b26a8` |
| 属性 | Read、Write、**Notify** |
| 编码 | **UTF-8 文本**（仅可打印 ASCII，勿发二进制/Hex） |
| 单包建议 | 写入 ≤ 256 字节（`CFG_BLE_RAW_RX_BUFFER_LEN`） |

### App 必须做的事

1. 连接 GATT 服务并发现上述特征。
2. 对特征 **订阅 Notify（CCCD 打开）**——所有回复都走 Notify，**不是** Write 的返回值。
3. 向同一特征 **Write** 发送命令字符串。
4. 在 Notify 回调里解析设备下发的文本。

> 未开 Notify 时，串口可能出现 `[BT] notify failed`，App 侧表现为「发了命令没反应」。

---

## 2. 命令通用格式

### 2.1 请求（App → 设备）

```
COMMAND
COMMAND:param1
COMMAND:param1,param2
```

| 规则 | 说明 |
|------|------|
| 分隔符 | 第一个 `:` 分隔命令与参数；参数内第一个 `,` 分隔 param1 / param2 |
| 大小写 | **不区分**（固件会转成大写再匹配） |
| 空白 | 首尾空白会被 trim（`SET_WIFI` 的 SSID/密码会 trim） |
| 无参数命令 | 不要加冒号，例如 `SCAN_WIFI`、`GET_WIFI`、`STOP` |

### 2.2 响应（设备 → App，Notify）

三类前缀：

| 前缀 | 含义 | 示例 |
|------|------|------|
| `OK` | 成功（可无后缀） | `OK`、`OK:scanning` |
| `FAIL:` | 失败 + 原因 | `FAIL:unknown command` |
| `DATA:` | 成功且带数据 | `DATA:connected,192.168.1.8` |

Notify 单条最大约 **512 字节**（`CFG_BLE_RESPONSE_MAX_LEN`）。

### 2.3 主动推送（无需发命令）

| 时机 | 内容 |
|------|------|
| WiFi 连接成功 | `DATA:connected,<IP>` |
| WiFi 连接失败 | `DATA:connect_failed` |

---

## 3. WiFi 配网

### 3.1 推荐流程

```mermaid
sequenceDiagram
    participant App
    participant Cube as Cube-X

    App->>Cube: SCAN_WIFI
    Cube-->>App: OK:scanning
    Note over Cube: 主循环内扫描 3~10s
    Cube-->>App: DATA:ssid1,rssi1|ssid2,rssi2|...

    App->>Cube: SET_WIFI:MySSID,MyPassword
    Cube-->>App: OK
    Note over Cube: 异步连接 WiFi
    Cube-->>App: DATA:connected,192.168.x.x

    App->>Cube: GET_WIFI
    Cube-->>App: DATA:connected,192.168.x.x
```

仍可用 `GET_WIFI` 轮询；连接成功/失败后设备也会 **主动 Notify** 一次。

### 3.2 命令一览

| 命令 | 参数 | 立即 Notify | 说明 |
|------|------|-------------|------|
| `SCAN_WIFI` | 无 | `OK:scanning` | 异步扫描；完成后第二条 Notify 为列表 |
| | | `DATA:...` 或 `DATA:` | 见 §3.3 |
| | | `FAIL:scan busy` | 上一次扫描尚未结束 |
| `SET_WIFI` | `ssid,password` | `OK` 或 `FAIL:...` | 开始连接；仅配网状态可用 |
| `GET_WIFI` | 无 | `DATA:connected,<ip>` 或 `DATA:disconnected` | 查询当前连接状态 |

### 3.3 `SCAN_WIFI` 列表格式

```
DATA:<ssid1>,<rssi1>|<ssid2>,<rssi2>|...
```

| 字段 | 说明 |
|------|------|
| `ssid` | 网络名称（最长 32 字符） |
| `rssi` | 信号强度，单位 dBm，**整数**（可为负） |
| 条目分隔 | `\|` |
| 排序 | 按 RSSI 从强到弱 |
| 条数上限 | 最多 **5** 条（`CFG_WIFI_SCAN_BLE_MAX_ENTRIES`） |
| 无结果 | `DATA:`（仅前缀） |

示例：

```
DATA:MyHome,-42|Guest_WiFi,-67|CMCC-5G,-80
```

### 3.4 `SET_WIFI` 格式与限制

```
SET_WIFI:<SSID>,<密码>
```

| 项目 | 说明 |
|------|------|
| 示例 | `SET_WIFI:MyHome,12345678` |
| 密码中的逗号 | **不支持**（逗号仅作 SSID 与密码分隔） |
| 成功 | 先 `OK`，连上后 `DATA:connected,<IP>` |
| 失败 | 连不上时 `DATA:connect_failed` |
| 状态限制 | 仅在「等待配网」或「上次连失败可重试」时接受 |

### 3.5 `GET_WIFI` 响应

| 状态 | 响应 |
|------|------|
| 已连接 | `DATA:connected,<IPv4>` |
| 未连接 | `DATA:disconnected` |

---

## 4. OLED 页面

### 4.1 页面 ID

| page_id | 页面 |
|---------|------|
| 0 | 时钟（NTP） |
| 1 | 加密货币 |
| 2 | 天气 |
| 3 | 大盘指数 |
| 4 | 表情（RoboEyes） |
| 5 | 智能家居（需编译启用 miio 功能） |

### 4.2 命令

| 命令 | 参数 | 响应 | 说明 |
|------|------|------|------|
| `PAGE` | `page_id` | `OK` / `FAIL:page switch failed` | 立即切换页面 |
| `GET_CAROUSEL` | 无 | `DATA:rotate` 或 `DATA:fixed,<page_id>` | 查询轮播模式 |
| `SET_CAROUSEL` | 见下 | `OK` / `FAIL:...` | 设置轮播或固定页 |

### 4.3 `SET_CAROUSEL` 参数

轮播模式（顺序由 `page_carousel.h` 的 `CFG_CAROUSEL_PAGE_LIST` 决定）：

```
SET_CAROUSEL:rotate
```

固定某一页：

```
SET_CAROUSEL:fixed,<page_id>
```

示例：`SET_CAROUSEL:fixed,0` 固定时钟页。

| 响应 | 含义 |
|------|------|
| `OK` | 设置成功 |
| `FAIL:invalid mode` | mode 不是 rotate/fixed |
| `FAIL:missing page_id` | fixed 未带 page_id |
| `FAIL:invalid page_id` | page_id 无效 |
| `FAIL:rotate failed` | 轮播列表为空 |

---

## 5. 电机（DRV8833）

| 命令 | 参数 | 响应 | 说明 |
|------|------|------|------|
| `FWD` | 可选 `speed` | `OK` / `FAIL:...` | 前进；speed **0–100**，默认 0 |
| `BWD` | 同上 | 同上 | 后退 |
| `LEFT` | 同上 | 同上 | 原地左转（差速） |
| `RIGHT` | 同上 | 同上 | 原地右转 |
| `STOP` | 无 | `OK` / `FAIL:...` | 停止 |

示例：`FWD:80`、`STOP`。

松手后自动停：间隔由 `user_config.h` 的 `CFG_MOTOR_IDLE_STOP_MS` 决定（默认 1500 ms）。

---

## 6. 表情（RoboEyes）

| 命令 | 参数 | 响应 | 说明 |
|------|------|------|------|
| `SET_EXPR` | mood | `OK` / `FAIL:invalid expr param` | 心情 |
| `EXPR_ANIM` | anim | 同上 | 播放动画 |
| `EXPR_POS` | pos | 同上 | 眼珠方向 |

### 参数取值

**SET_EXPR（mood）**：`default`、`happy`、`tired`、`angry`

**EXPR_ANIM（anim）**：`blink`、`confused`、`laugh`

**EXPR_POS（pos）**：`default`、`n`、`ne`、`e`、`se`、`s`、`sw`、`w`、`nw`

示例：`SET_EXPR:happy`、`EXPR_ANIM:blink`、`EXPR_POS:ne`。

---

## 7. 智能家居（可选）

需在 `src/config/cfg_smart_home.h` 配置设备。详见 [plans/2026-05-27-smart-home-terminal.md](plans/2026-05-27-smart-home-terminal.md)。

| 命令 | 参数 | 响应 | 说明 |
|------|------|------|------|
| `HOME_ON` | 可选 `index` | `OK` / `FAIL:on failed` | 开指定设备 |
| `HOME_OFF` | 可选 `index` | `OK` / `FAIL:off failed` | 关指定设备 |
| `HOME_LIST` | 无 | `DATA:...` | 设备列表 |

`HOME_LIST` 格式：

```
DATA:<index>:<name>:<state>|<index>:<name>:<state>|...
```

`state`：`on` / `off` / `offline`。示例：`DATA:0:客厅灯:on|1:卧室插座:offline`

---

## 8. 其它命令

| 命令 | 参数 | 响应 | 说明 |
|------|------|------|------|
| `STATUS` | 无 | `DATA:status_placeholder` | 占位，待扩展 |
| `INFO` | `title,content` | `FAIL:no info callback` | 当前固件 **未注册** 回调 |

---

## 9. 错误码速查（FAIL）

| 响应 | 常见原因 |
|------|----------|
| `FAIL:unknown command` | 命令拼写错误 |
| `FAIL:invalid command format` | 空包或解析失败 |
| `FAIL:use utf-8 text not hex` | 写入非 ASCII 文本 |
| `FAIL:no wifi callback` | 非配网状态发 `SET_WIFI` |
| `FAIL:wifi config failed` | SSID 空或状态不允许 |
| `FAIL:scan busy` | 连续发 `SCAN_WIFI` |
| `FAIL:no motor callback` | 电机未初始化 |
| `FAIL:page switch failed` | page_id 无效 |
| `FAIL:no info callback` | `INFO` 未实现 |

---

## 10. nRF Connect 快速试

1. 连接 `Cube-X` → 特征 `beb5483e-...`。
2. 订阅 **Notify**。
3. Write：`SCAN_WIFI` → `OK:scanning`，再 `DATA:...`。
4. Write：`SET_WIFI:SSID,密码` → `OK`，成功后 `DATA:connected,x.x.x.x`。
5. Write：`GET_WIFI` → `DATA:connected,...` 或 `DATA:disconnected`。

---

## 11. 实现位置

| 项目 | 文件 |
|------|------|
| 命令解析 | `src/service/bluetooth_service.cpp` |
| BLE Notify | `src/hardware/bluetooth.cpp` |
| 轮播 | `src/service/page_carousel_service.cpp` |
| 页面 ID | `src/config/cfg_system.h` |
