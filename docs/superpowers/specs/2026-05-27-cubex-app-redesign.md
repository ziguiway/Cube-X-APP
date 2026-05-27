# Cube-X App 重新设计规格

## 概述

Cube-X 是一个 ESP32-C3 桌面信息方块的配套 Android App。当前 App 仅暴露了 5 个 BLE 命令（SCAN_WIFI, SET_WIFI, GET_WIFI, PAGE, STATUS），而硬件支持 17+ 个命令。本次重新设计的目标：

1. **补全功能** — 暴露硬件全部能力（电机控制、表情系统、轮播配置、自定义信息）
2. **重新设计 UI** — 从通用 Material Design 升级为有品牌感的简洁克制风格
3. **重构架构** — 底部导航、路由系统、完善的数据层

## 设计决策

| 决策项 | 选择 | 理由 |
|--------|------|------|
| 视觉风格 | 简洁克制（瑞士设计） | 结构化网格、大量留白、深靛蓝+红色点缀 |
| 导航结构 | 底部导航栏 4 Tab | 首页/遥控/表情/设置，单手操作友好 |
| 首页布局 | 数据仪表盘 | 实时镜像设备数据，信息密度适中 |
| 遥控器 | 十字方向键 + 速度滑块 | 直觉操作，像游戏手柄 |
| 表情控制 | 脸部优先 | 顶部眼睛预览，下方心情/动画/视线分区 |
| 连接流程 | 向导式分步 | 蓝牙→WiFi 分步引导，进度条，新手友好 |

## 视觉设计系统

### 色彩

```
主色:     #1A1A2E  (深靛蓝)
强调色:   #E94560  (红色)
成功色:   #00C853  (绿色)
背景色:   #FAFAFA  (浅灰)
卡片背景: #FFFFFF  (白色)
文字主色: #1A1A2E  (深靛蓝)
文字次色: #666666  (灰色)
文字辅助: #999999  (浅灰)
分割线:   #EEEEEE  (极浅灰)
```

### 字体

- 标题/正文: DM Sans (通过 google_fonts 加载)
- 数据/代码: JetBrains Mono (通过 google_fonts 加载)

### 圆角

- 卡片: 16px
- 按钮: 10px
- 输入框: 10px
- 小元素: 8px

### 阴影

- 卡片: `box-shadow: 0 2px 12px rgba(0,0,0,0.06)`
- 浮动元素: `box-shadow: 0 4px 20px rgba(0,0,0,0.1)`

## 信息架构

### 底部导航

| Tab | 图标 | 页面 |
|-----|------|------|
| 首页 | home | 设备状态仪表盘 |
| 遥控 | gamepad | 电机控制 + 页面切换 |
| 表情 | emoji | 表情/心情/动画控制 |
| 设置 | settings | 配网、轮播、设备信息 |

### 页面清单

#### 1. 连接流程（无底部导航）

**Step 1: 蓝牙扫描页**
- 品牌 Logo + "Cube-X" 标题
- 设备列表（大卡片样式，显示名称 + RSSI）
- 扫描进度指示器
- 点击设备 → 连接 → 自动进入 Step 2

**Step 2: WiFi 配网页**
- 进度条（第 2 步 / 共 2 步）
- WiFi 列表（扫描结果，显示 SSID + 信号强度）
- 手动输入 SSID 输入框
- 密码输入框
- "开始配网" 按钮
- 配网成功 → 进入首页

**Step 3: 等待页（配网中）**
- 加载动画
- 状态轮询（每 2 秒）
- 成功/失败反馈

#### 2. 首页 — 数据仪表盘

- 顶部：设备名称 + 连接状态指示灯 + IP 地址
- 2x2 数据卡片网格：
  - 时钟卡片（当前时间 + NTP 状态）
  - 天气卡片（温度 + 天气状况 + 城市）
  - 加密货币卡片（BTC 价格 + 涨跌幅）
  - 行情卡片（上证指数 + 涨跌幅）
- 底部：当前页面标签 + 轮播状态
- 数据每 3 秒通过 STATUS 命令刷新

#### 3. 遥控页

- 顶部区域：电机控制
  - 十字方向键（上/下/左/右/停）
  - 速度滑块（0-100）
  - 停止按钮（红色，居中）
- 分割线
- 底部区域：页面切换
  - 5 个页面按钮（时钟/加密/天气/行情/表情）
  - 高亮当前活动页面

#### 4. 表情页

- 顶部：眼睛预览区域（简化的眼睛图形，反映当前表情）
- 心情选择：4 宫格卡片
  - 开心 / 默认 / 疲倦 / 生气
  - 高亮当前心情
- 动画按钮：3 个
  - 眨眼 / 困惑 / 大笑
- 视线方向：3 个按钮
  - 左看 / 默认 / 右看

#### 5. 设置页

- WiFi 配网（跳转配网流程）
- 轮播配置
  - 模式切换：循环 / 固定
  - 页面顺序调整
  - 停留时间设置
- 设备信息
  - 蓝牙状态
  - WiFi 状态
  - IP 地址
  - 当前页面
- 关于
  - 协议版本
  - App 版本
  - BLE UUID 信息

## 架构设计

### 技术栈

| 层 | 技术 |
|----|------|
| 路由 | go_router |
| 状态管理 | flutter_riverpod（保持不变） |
| BLE | flutter_blue_plus（保持不变） |
| 字体 | google_fonts |
| UI | Material 3 + 自定义主题 |

### 目录结构

```
lib/
  main.dart
  app.dart                          -- MaterialApp.router + 主题
  router.dart                       -- GoRouter 配置
  providers.dart                    -- Riverpod providers

  design/
    colors.dart                     -- 色彩常量
    typography.dart                 -- 字体样式
    components.dart                 -- 可复用 UI 组件

  core/
    ble/
      ble_client.dart               -- 保持不变
      ble_command.dart              -- 扩展：新增全部命令
      ble_constants.dart            -- 扩展：新增表情/电机常量
    permissions/
      ble_permissions.dart          -- 保持不变

  domain/
    models/
      ble_response.dart             -- 保持不变
      device_status.dart            -- 扩展：表情状态
      scanned_device.dart           -- 保持不变
      wifi_ap.dart                  -- 保持不变
      wifi_status.dart              -- 保持不变
      carousel_config.dart          -- 新增：轮播配置模型
      expression_state.dart         -- 新增：表情状态模型
    repositories/
      device_repository.dart        -- 扩展：新增方法

  data/
    cube_device_repository.dart     -- 扩展：实现新方法

  features/
    connection/                     -- 新增：连接流程
      scan_step_page.dart           -- 蓝牙扫描步骤
      wifi_step_page.dart           -- WiFi 配网步骤
      waiting_page.dart             -- 配网等待页
    home/
      home_page.dart                -- 数据仪表盘
      data_card.dart                -- 数据卡片组件
    remote/
      remote_page.dart              -- 遥控页
      dpad_widget.dart              -- 十字方向键组件
      speed_slider.dart             -- 速度滑块组件
      page_switcher.dart            -- 页面切换组件
    expression/
      expression_page.dart          -- 表情页
      eye_preview.dart              -- 眼睛预览组件
      mood_selector.dart            -- 心情选择组件
    settings/
      settings_page.dart            -- 设置页
      carousel_settings.dart        -- 轮播配置页
```

### BLE 命令扩展

当前 App 使用的命令：
- SCAN_WIFI, SET_WIFI, GET_WIFI, PAGE, STATUS

需要新增的命令：
- FWD, BWD, LEFT, RIGHT, STOP — 电机控制
- SET_EXPR — 心情切换
- EXPR_ANIM — 触发动画
- EXPR_POS — 视线方向
- GET_CAROUSEL, SET_CAROUSEL — 轮播配置
- INFO — 自定义信息显示

### DeviceRepository 扩展

```dart
// 新增方法
Future<BleResponse> sendMotorCommand(String direction, int speed);
Future<BleResponse> stopMotor();
Future<BleResponse> setExpression(String mood);
Future<BleResponse> triggerAnimation(String anim);
Future<BleResponse> setEyePosition(String position);
Future<CarouselConfig?> getCarouselConfig();
Future<BleResponse> setCarouselMode(String mode, {int? pageId});
Future<BleResponse> sendInfo(String title, String content);
```

### 状态管理

使用 Riverpod 的 StateNotifier 管理：

1. **ConnectionState** — 蓝牙/WiFi 连接状态
2. **DeviceState** — 设备状态（页面、表情、轮播）
3. **MotorState** — 电机状态（方向、速度）

## 测试策略

- 单元测试：BLE 命令解析（扩展到新命令）
- 组件测试：新 UI 组件
- 集成测试：连接流程完整路径
- 保持现有测试通过

## 实施顺序

1. 设计系统（colors, typography, components）
2. 路由系统（go_router）
3. BLE 层扩展（新命令、新模型）
4. Repository 层扩展
5. 连接流程页面
6. 首页仪表盘
7. 遥控页
8. 表情页
9. 设置页
10. 主题集成和整体调试
