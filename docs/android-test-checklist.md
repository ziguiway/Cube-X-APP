# Android 真机测试清单

## 环境

- [ ] Android 10 设备一台
- [ ] Android 12+ 设备一台
- [ ] Cube-X 固件已烧录，串口可观察日志
- [ ] 可选：nRF Connect 对照同一命令

## 权限

- [ ] 首次启动授予蓝牙扫描/连接
- [ ] Android 10 授予定位后可见 BLE 扫描结果

## 扫描连接

- [ ] 能扫到名为 Cube-X 的设备
- [ ] 点击连接后进入 WiFi 配网页
- [ ] 连接失败有错误提示

## WiFi 配网

- [ ] 自动 `SCAN_WIFI` 列表有 SSID 与 RSSI
- [ ] 选手动 SSID + 密码可配网
- [ ] `SET_WIFI` 后设备 OLED 显示连接中
- [ ] 约 15s 内 App 显示 IP 并进入控制页
- [ ] 错误密码：超时或失败提示，可返回重试

## 设备控制

- [ ] `GET_WIFI` 显示已连接 IP
- [ ] PAGE 0–3 切换 OLED 对应页面，SnackBar 显示 OK
- [ ] 断开蓝牙回到扫描页

## 回归

- [ ] 已配网设备重启后，连接 BLE 可直接切页无需重配网
