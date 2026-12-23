<div align="center">

<img src="branding/banner.svg" alt="TSIG — Transmuting Stone into Gold" width="100%" />

# TSIG · 点石成金

**Transmuting Stone into Gold**

把一块沉默的石头，写成一行有温度的字。

写字机 / 笔式绘图机的全平台创作终端 · gfont 字库工坊 · GRBL 一等公民固件兼容层 · 包罗万象的工具箱

[![Flutter](https://img.shields.io/badge/Flutter-全平台-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![CI](https://github.com/yingo-server/TSIG/actions/workflows/flutter-ci.yml/badge.svg)](https://github.com/yingo-server/TSIG/actions/workflows/flutter-ci.yml)
[![Decompile CI](https://github.com/yingo-server/TSIG/actions/workflows/decompile.yml/badge.svg)](https://github.com/yingo-server/TSIG/actions/workflows/decompile.yml)
[![Protocol](https://img.shields.io/badge/protocol-whitepaper-C9A227)](docs/whitepaper/TSIG-Protocol-Whitepaper.md)
[![gfont](https://img.shields.io/badge/gfont-v3--v8%20%2B%20enjoy-1F1B16)](docs/whitepaper/gfont-format.md)
[![License](https://img.shields.io/badge/license-Apache--2.0-6B7280)](LICENSE)

[功能总表](docs/FEATURES.md) · [架构](docs/ARCHITECTURE.md) · [通信白皮书](docs/whitepaper/TSIG-Protocol-Whitepaper.md) · [gfont 规范](docs/whitepaper/gfont-format.md) · [品牌](docs/BRAND.md)

</div>

---

## 这是什么

TSIG 是一套面向 **奎享 KDraw / GRBL 写字机 / 笔式绘图机** 的开源全平台工具链：

- **读得懂字库**：完整解析 `.gfont`（v3/v5/v6/v7/v8 与明文 `enjoy` 容器），支持 TEA-CBC 头解密、ZIP 字形、贝塞尔控制点、写回与转换；同时支持自研随机访问 `.tfont`。
- **画得出好字**：排版、分页、分栏、网格、字间距、行距、随机抖动、旋转镜像、多字体混排，即时笔画预览。
- **看得见的 MD3E**：40,000 行 Flutter 代码、10 层 `lib/ui` 设计系统；弹簧动效（`Springs.expressive*`）、`LoadingIndicator`、28 dp 弹层、全圆按钮；约 420 件工具箱工具全部使用 Material 3 Expressive 原生组件。
- **说得通机器**：统一的 `FirmwareDialect` 兼容层 —— **GRBL 为一等公民**，同一契约接入 Marlin / K_AT / EBB(AxiDraw) / Raw。传输覆盖串口、TCP、UDP 发现、WebSocket 与 Mock 模拟器。
- **发得比谁都快**：字符计数（character-counting）批发送、ACK 窗口、RTT 统计、行级重发、断点续写；比逐行等待的发送器减少大量往返空等。
- **装得下创作**：春联、请柬、奖状、信纸、明信片、日历……以及 G-code 分析器、轨迹模拟器、字库体检、单位换算、纸张库等**包罗万象的工具箱**。
- **跑在每一块屏幕上**：Flutter 单代码库 → Android / iOS / Windows / macOS / Linux，手机、平板、桌面自适应布局。

> 品牌：**点石成金 / Transmuting Stone into Gold**。界面只使用 **Material 3 Expressive（MD3E）**：`material_ui` + `ColorScheme.fromSeed(seed #C9A227, expressive)` + `Typography.material2025` + `StyleVariant.material3Expressive`；图标体系由 **Lawnicons**（模块）、**Font Awesome**（动作）与 **Material Design Icons**（工具细项）共同构成。

## 截图与演示

| 创作台 | 字库工坊 | 机器控制 | 工具箱 |
|---|---|---|---|
| _桌面端自适应三栏_ | _gfont 元数据 / 字形 / 体检_ | _GRBL 兼容层 / 点动 / 控制台_ | _注册表驱动的工具网格_ |

- 最新构建：见 [Releases](https://github.com/yingo-server/TSIG/releases)

## 仓库结构

```text
TSIG/
├── app/                     Flutter 全平台应用（lib/ 分层见 docs/ARCHITECTURE.md）
│   ├── lib/app/             主题、外壳、路由、自适应布局
│   ├── lib/core/            字体、排版、规划、协议、传输、设备、存储（纯 Dart，可单测）
│   ├── lib/features/        创作台 / 字库工坊 / 机器 / 工具箱 / 设置 / 资产库
│   └── assets/              Lawnicons SVG、演示字体、品牌资源
├── docs/
│   ├── FEATURES.md          功能总表（本项目的"路线图宪法"）
│   ├── ARCHITECTURE.md      分层架构与模块契约
│   ├── whitepaper/          TSIG 通信白皮书 · gfont 格式规范 · 反编译与可信度档案
│   └── ...
├── tools/                   gfont 探针、演示字体生成、协议仿真脚本
├── samples/                 KDraw 1.9.2 原始样本（仅用于兼容性研究）
├── analysis/                CI 反编译产物（不入库，随 workflow artifact 发布）
└── .github/workflows/       decompile.yml（CI 反编译）· flutter-ci.yml（多平台构建）
```

## 下载

- [Android APK](https://github.com/yingo-server/TSIG/releases/download/v0.1.0/TSIG-v0.1.0-android.apk)
- [Linux 桌面版](https://github.com/yingo-server/TSIG/releases/download/v0.1.0/TSIG-v0.1.0-linux.zip)
- [Windows 桌面版](https://github.com/yingo-server/TSIG/releases/download/v0.1.0/TSIG-v0.1.0-windows.zip)
- macOS 版由 CI 构建（见 Actions artifacts）

## 快速开始

```bash
cd app
flutter pub get
flutter run -d linux         # 桌面预览
flutter run -d linux         # 桌面
flutter build apk --release  # Android
```

没有硬件也能玩：机器页内置 **Mock GRBL / Marlin / K_AT / EBB 模拟器**，握手、状态轮询、流式发送、错误注入一应俱全。

> 本地构建小贴士：Android 构建如遇 `flutter_libserialport` 的旧 Gradle `jcenter()`，把插件 `android/build.gradle` 中的 `jcenter()` 替换为 `mavenCentral()`（CI 已自动处理）；macOS 构建需 `brew install automake libtool` 以编译 libserialport。

### 字库探针

```bash
python3 tools/gfont_probe.py samples/demo.gfont      # 查看版本、元数据、字形数、包围盒
python3 tools/gfont_probe.py --dump 永 samples/*.gfont
python3 tools/gfont_convert.py in.gfont out.tfont    # 转随机访问 tfont
```

## CI 反编译（核心逻辑）

`decompile.yml` 在 GitHub Actions 中完成所有重操作，本地不跑：

1. `apktool` 解包资源与 Manifest；
2. Android 模拟器（TCG 软件仿真，API 24）+ Frida 运行 App，用自研内存扫描器从进程转储真实 DEX（绕过 360 加固的静态加密壳）；
3. `jadx` 反编译为 Java 源码（实测 24 个内存 DEX → 2089 个 Java 文件）；
4. 产物（`analysis/apktool`、`analysis/jadx`、`analysis/dexdump`）打包为 workflow artifact，并把摘要写入 `analysis/SUMMARY.md`。

> 反编译结果仅用于互操作性与协议兼容研究；参见 [可信度与来源](docs/whitepaper/CREDIBILITY.md)。

## 协议与可信度

TSIG 通信白皮书把每条结论标注为三级：

| 级别 | 含义 |
|---|---|
| **A · 已验证** | 来自公开规范（GRBL 官方文档 / Marlin / EiBotBoard 指令集）或本仓库 CI 反编译 / 样本二进制直接验证 |
| **B · 社区交叉验证** | 至少两个独立开源实现一致（如 CNCDraw、writing-machine、kdraw-gfont-tools） |
| **C · 推导/扩展** | TSIG 为提升性能或补齐能力而设计的扩展，明确标注、向后兼容、可关闭 |

## 参与贡献

- 有新固件？实现 `FirmwareDialect` 并在 `docs/whitepaper` 增加方言章节。
- 有新工具？在 `lib/features/toolbox/tool_catalog.dart` 注册即可出现在工具箱。
- 改样式？只改 `lib/ui/tokens/` 与 `app/theme.dart`；页面不写裸色值、裸字号、裸圆角。
- 有字库样本？欢迎提交到 `samples/` 并补一条 gfont 测试用例。

## 许可证与致谢

- 代码：Apache-2.0
- 文档：CC BY-SA 4.0（除非另有说明）
- 图标：Lawnicons（Apache-2.0）、Font Awesome Free（CC BY 4.0 / OFL / MIT）、Material Design Icons（Apache-2.0），详见 [NOTICE](NOTICE)。
- 感谢开源社区对 gfont 格式与 KDraw 协议的研究：`CNCDraw`、`kdraw-gfont-tools`、`gfont-print-studio`、`kvenjoy_utils`、`writing-machine` 等，详见 [参考资料](docs/whitepaper/CREDIBILITY.md)。

<sub>TSIG 与奎享科技（Kvenjoy）无隶属关系；KDraw 为其各自权利人的商标。本项目为独立互操作性研究。</sub>
