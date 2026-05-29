/// 固件 STATUS 中的 `mode` 字段，决定 App 应进入配网还是控制页。
enum DeviceMode {
  /// 首次使用或已 `CLEAR_WIFI`，需走 WiFi 配网向导。
  setup,

  /// 已完成配网，进入控制主页（即使 WiFi 临时断开也不跳配网）。
  ready,
}
