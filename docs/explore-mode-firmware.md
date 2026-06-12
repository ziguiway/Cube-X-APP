# 自由探索模式 — 固件实现文档

本文档描述固件端需要实现的 **Explore Mode（自由探索模式）** BLE 命令。
App 端已实现对应的控制 UI，以下命令格式与 App 预期严格一致。

---

## 1. 概述

自由探索模式让 Cube-X 自主移动：随机看方向 → 短距移动 → 停下 → 再看新方向，配合表情动画。

- 探索中电机由固件自主控制，App 的手动遥控命令仍可发送但会被探索行为覆盖
- 停止探索后自动恢复之前的状态（页面、表情等）
- 所有参数设置命令在探索中和探索外均可发送，立即生效
- **重启后恢复默认值**

---

## 2. 基础控制命令

### 2.1 启动探索

```
EXPLORE:ON
```

| 响应 | 条件 |
|------|------|
| `OK` | 成功启动 |
| `OK:already on` | 已在探索中，重复发送 |

### 2.2 停止探索

```
EXPLORE:OFF
```

| 响应 | 条件 |
|------|------|
| `OK` | 成功停止 |
| `OK:already off` | 未在探索中，重复发送 |

**注意**：`EXPLORE:OFF` 的状态切换在主循环延迟执行（~100ms）。App 发送 OFF 后如需查询 STATUS，会等待 150ms。

### 2.3 查询探索状态

```
EXPLORE:STATUS
```

| 响应 | 含义 |
|------|------|
| `DATA:explore=on` | 探索中 |
| `DATA:explore=off` | 未探索 |

---

## 3. 参数设置命令

所有参数命令在探索中和探索外均可发送，设置立即生效。

### 3.1 移动速度

```
SET_EXPLORE_SPEED:<n>
SET_EXPLORE_SPEED:<min>,<max>
```

| 参数 | 说明 |
|------|------|
| 单值 `n` | 固定速度，范围 **0–100** |
| 范围 `min,max` | 随机范围，固件每次移动时从 `[min, max]` 随机取值 |

**默认值**：`20,20`（固定 20%）

| 响应 | 条件 |
|------|------|
| `OK:speed=<n>` | 设置成功（单值） |
| `OK:speed=<min>,<max>` | 设置成功（范围） |
| `FAIL:speed 0-100` | 超出范围 |

### 3.2 看方向时间

```
SET_EXPLORE_LOOK:<minMs>,<maxMs>
```

每次停下后看不同方向的停留时间范围。

| 参数 | 说明 |
|------|------|
| `minMs` | 最短时间（毫秒） |
| `maxMs` | 最长时间（毫秒） |

**默认值**：`5000,18000`（5–18 秒）

| 响应 | 条件 |
|------|------|
| `OK:look=<minMs>,<maxMs>` | 设置成功 |
| `FAIL:look min>max` | min > max |

### 3.3 移动时间

```
SET_EXPLORE_MOVE:<minMs>,<maxMs>
```

每次移动的持续时间范围。

| 参数 | 说明 |
|------|------|
| `minMs` | 最短时间（毫秒） |
| `maxMs` | 最长时间（毫秒） |

**默认值**：`800,2500`（0.8–2.5 秒）

| 响应 | 条件 |
|------|------|
| `OK:move=<minMs>,<maxMs>` | 设置成功 |
| `FAIL:move min>max` | min > max |

### 3.4 探索表情

```
SET_EXPLORE_MOOD:<mood>
```

| mood 值 | 说明 |
|---------|------|
| `default` | 默认表情 |
| `happy` | 开心 |
| `tired` | 疲惫 |
| `angry` | 生气 |

**默认值**：`default`

| 响应 | 条件 |
|------|------|
| `OK:mood=<mood>` | 设置成功 |
| `FAIL:invalid mood` | mood 值非法 |

### 3.5 困惑概率

```
SET_EXPLORE_CONFUSED:<chance>
```

每次转向时触发困惑动画的概率。

| 参数 | 说明 |
|------|------|
| `chance` | 概率百分比，范围 **0–100** |

**默认值**：`15`（15% 概率）

| 响应 | 条件 |
|------|------|
| `OK:confused=<chance>` | 设置成功 |
| `FAIL:confused 0-100` | 超出范围 |

---

## 4. 配置查询

```
GET_EXPLORE_CONFIG
```

返回当前所有探索参数。

**响应格式**：

```
DATA:speed=<min>,<max>,look=<lookMinMs>,<lookMaxMs>,move=<moveMinMs>,<moveMaxMs>,mood=<mood>,confused=<chance>
```

**示例**：

```
DATA:speed=20,20,look=5000,18000,move=800,2500,mood=default,confused=15
```

| 字段 | 说明 |
|------|------|
| `speed` | 速度范围（min,max 或单值） |
| `look` | 看方向时间范围（ms） |
| `move` | 移动时间范围（ms） |
| `mood` | 探索表情 |
| `confused` | 困惑概率（0–100） |

---

## 5. 响应正则速查

```
基础控制:
  ON:      ^OK(:already on)?$
  OFF:     ^OK(:already off)?$
  STATUS:  ^DATA:explore=(on|off)$

参数设置:
  SPEED:       ^OK:speed=\d+(,\d+)?$
  SPEED_FAIL:  ^FAIL:speed 0-100$
  LOOK:        ^OK:look=\d+,\d+$
  LOOK_FAIL:   ^FAIL:look min>max$
  MOVE:        ^OK:move=\d+,\d+$
  MOVE_FAIL:   ^FAIL:move min>max$
  MOOD:        ^OK:mood=\w+$
  MOOD_FAIL:   ^FAIL:invalid mood$
  CONFUSED:    ^OK:confused=\d+$
  CONFUSED_FAIL: ^FAIL:confused 0-100$
```

---

## 6. 行为规范

### 6.1 探索循环

```
1. 随机选一个看的方向
2. 用表情（look duration）看该方向
3. 朝该方向移动（move duration）
4. 停下
5. 可能触发困惑动画（confused chance 概率）
6. 回到 1
```

### 6.2 表情联动

- 探索中使用 `SET_EXPLORE_MOOD` 设置的表情
- 触发困惑时播放 `EXPR_ANIM:confused`
- 停止探索后恢复之前的表情状态

### 6.3 与遥控互斥

- `EXPLORE:ON` 成功后，固件自主控制电机
- App 的 `FWD`/`BWD`/`LEFT`/`RIGHT` 命令固件仍可接受，但会被探索行为覆盖
- `EXPLORE:OFF` 后遥控恢复正常

### 6.4 状态切换延迟

`EXPLORE:OFF` 的状态切换在主循环延迟执行（~100ms），App 发送 OFF 后等待 150ms 再查询 STATUS。

### 6.5 断线行为

BLE 断线时自动停止探索，恢复之前状态。

---

## 7. 默认值汇总

| 参数 | 默认值 | 说明 |
|------|--------|------|
| 速度 | `20,20` | 固定 20%，低速适合桌面 |
| 看方向时间 | `5000,18000` | 5–18 秒 |
| 移动时间 | `800,2500` | 0.8–2.5 秒 |
| 表情 | `default` | 默认表情 |
| 困惑概率 | `15` | 15% |

---

## 8. 测试用例

```
# 基本流程
EXPLORE:STATUS → DATA:explore=off
EXPLORE:ON → OK
EXPLORE:STATUS → DATA:explore=on
EXPLORE:OFF → OK
EXPLORE:STATUS → DATA:explore=off

# 重复操作
EXPLORE:ON → OK:already on
EXPLORE:OFF → OK:already off

# 速度调节
SET_EXPLORE_SPEED:20 → OK:speed=20
SET_EXPLORE_SPEED:50 → OK:speed=50
SET_EXPLORE_SPEED:10,30 → OK:speed=10,30
SET_EXPLORE_SPEED:150 → FAIL:speed 0-100

# 看方向时间
SET_EXPLORE_LOOK:5000,18000 → OK:look=5000,18000
SET_EXPLORE_LOOK:3000,10000 → OK:look=3000,10000

# 移动时间
SET_EXPLORE_MOVE:800,2500 → OK:move=800,2500
SET_EXPLORE_MOVE:500,1500 → OK:move=500,1500

# 表情
SET_EXPLORE_MOOD:happy → OK:mood=happy
SET_EXPLORE_MOOD:default → OK:mood=default
SET_EXPLORE_MOOD:xxx → FAIL:invalid mood

# 困惑概率
SET_EXPLORE_CONFUSED:15 → OK:confused=15
SET_EXPLORE_CONFUSED:0 → OK:confused=0
SET_EXPLORE_CONFUSED:150 → FAIL:confused 0-100

# 探索中动态配置
EXPLORE:ON → OK
SET_EXPLORE_SPEED:30 → OK:speed=30
SET_EXPLORE_MOOD:happy → OK:mood=happy
SET_EXPLORE_CONFUSED:50 → OK:confused=50
EXPLORE:OFF → OK

# 配置查询
GET_EXPLORE_CONFIG → DATA:speed=30,30,look=5000,18000,move=800,2500,mood=happy,confused=50
```

---

## 9. 实现建议

| 项目 | 建议 |
|------|------|
| 服务类 | `ExploreService`（类似 `PageCarouselService`） |
| 状态 | `STATE_EXPLORE` 枚举值 |
| 命令注册 | 在 `BluetoothService` 中注册 `EXPLORE`、`SET_EXPLORE_*`、`GET_EXPLORE_CONFIG` |
| 参数存储 | 内存变量，重启恢复默认值 |
| 随机数 | `esp_random()` 或 `random()` |
| 主循环 | 非阻塞状态机，避免 `delay()` |
