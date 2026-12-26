# TSIG App（Flutter 客户终端）

> 分层架构：`kernel → base → domain → surface(view / controller / pages)`。
> 设计与架构见仓库根目录 `docs/ARCHITECTURE.md`、`docs/OGL_STUDY.md`。

## 运行

```bash
cd app
flutter pub get
flutter test
flutter run -d <device>
```

平台工程（Android / iOS / Linux / macOS / Windows）已随仓库提供，无需再 `flutter create`。

## 验证基线（本地 / CI）

```bash
flutter analyze                 # 0 issues
flutter test                    # 35 tests
python3 ../tools/layer_audit.py --fatal
python3 ../tools/surface_audit.py --fatal
```

## Android 权限说明

- `INTERNET` / `ACCESS_NETWORK_STATE`：TCP / WebSocket 连接写字机 Wi-Fi 模块。
- `android.hardware.usb.host`（非必需特性）：USB OTG 串口；实际设备为 Android 时使用
  `usb_serial` 插件，首次打开会弹出系统 USB 权限请求，拒绝会显示中文错误并**不会**自动重试。
- `res/xml/device_filter.xml`：FTDI / CH340 / CP210x / PL2303 / ESP USB Serial 等常见芯片。

## 串口说明

- Android：`usb_serial`（自带 vendored usb-serial-for-android 驱动，无需 JitPack）。
- Linux / Windows / macOS / iOS：`flutter_libserialport` 的本地修补副本
  `third_party/flutter_libserialport`（修复上游 `jcenter()` 已下线问题）。
- Linux 桌面构建需要 `libserialport-dev` 等系统依赖（CI 已安装）。

## 持久化

| 数据 | 存储 |
|---|---|
| 设置 `tsig.settings.v1` | SharedPreferences |
| 工作区 `tsig.workspace.v1` | SharedPreferences |
| 工程列表 `tsig.projects.v1` | SharedPreferences（JSON 数组，v1 编码串） |
| 字库索引 `tsig.fonts.v1` | SharedPreferences |
| 导入字库二进制 | 应用支持目录 `tsig/`（`path_provider`），临时文件 + rename 原子写入 |
