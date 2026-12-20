# 架构设计 · TSIG

> 原则：**模块化分层；协议与字体核心不依赖 UI；方言是插件；工具箱是注册表。**  
> 框架设计允许"过拟合"到真实场景：为写字机的每一种真实约束（字符计数、缺纸、延时单位、脱机主板）显式建模，而不是做成通用 CNC 抽象后再打补丁。

## 1. 分层

```text
┌──────────────────────────── UI 层（features / widgets） ────────────────────────────┐
│ HomeShell(自适应导航)  Studio  FontLab  Machine  Toolbox  Library  Settings          │
│          ▲ 只通过 Provider/ChangeNotifier 读取应用服务；不直接碰 Transport             │
└──────────┼──────────────────────────────────────────────────────────────────────────┘
           │
┌──────────┴──────────── 应用服务层（lib/core/app） ───────────────────────────────────┐
│ AppState · DeviceService · JobService · FontRepository · TemplateRegistry · Settings │
│ 组合 core 模块；管理生命周期；持久化（shared_preferences + 沙箱 JSON）                   │
└──────────┬──────────────────────────────────────────────────────────────────────────┘
           │
┌──────────┴──────────── 核心领域层（lib/core，纯 Dart） ───────────────────────────────┐
│ models:    FontMeta / Glyph / Stroke / PageConfig / MachineProfile / Job / Toolpath   │
│ gfont:     GFontCodec(+ TEA-CBC, ZIP) · TFontCodec · FontLoader · FontHealth           │
│ layout:    LayoutEngine（文本→行→页，混排/浮动/网格）· TextShaper                        │
│ planner:   PathPlanner（缩放/旋转/镜像/偏移、笔画排序、RDP、抖动）→ Toolpath            │
│ gcode:     CommandLine · GCodeEmitter（方言无关动作 → 文本命令）                         │
│ protocol:  FirmwareDialect · LineProtocol · JobStreamer · TsigOffFrame/Codec           │
│ transport: Transport 接口 → Serial / Tcp / UdpDiscovery / WebSocket / Mock             │
│ store:     ProjectCodec(.tsig) · MachineStore · FontStore · HistoryStore               │
└──────────┬──────────────────────────────────────────────────────────────────────────┘
           │
┌──────────┴──────────── 平台适配层（lib/platform 条件导入） ───────────────────────────┐
│ serial_io.dart (flutter_libserialport)  ·  serial_web.dart (stub / WebSerial 预留)     │
│ file_io.dart (file_selector)            ·  log_io.dart (沙箱文件)                      │
└─────────────────────────────────────────────────────────────────────────────────────┘
```

### 1.1 依赖规则（禁止反向依赖）

- `features/*` 可以依赖 `core/app` 与 `core/models`；不得直接 import `transport` 实现。
- `core/protocol` 不得 import `flutter/*`；不得 import `transport` 实现，只依赖 `Transport` 接口与 `DeviceEvent`。
- `core/gfont`、`core/planner`、`core/layout` 不得依赖 `protocol`。
- 平台适配文件只能被 `transport/factory.dart` 通过**条件导入**引用（Web 构建不打包 `dart:io` 串口实现）。
- 任何 `core` 模块必须可在 `flutter test`（纯 VM）中运行；UI 测试不是协议测试的前提。

## 2. 模块契约

### 2.1 gfont（`lib/core/gfont/`）

| 文件 | 职责 |
|---|---|
| `tea_cipher.dart` | TEA 16 轮 + CBC 填充/去填充（与 `kvenjoy_utils` 位级一致） |
| `gfont_codec.dart` | 读取/写回 v3–v8、`enjoy` 探测、ZIP（使用 `archive` 包或纯 Dart 解码）|
| `glyph.dart` | `Glyph{code, List<Stroke>}`，`Stroke` 支持 Line/Bezier 控制点 |
| `font_loader.dart` | 文件/字节加载、缓存、缩放入口 `pointScale()` |
| `font_health.dart` | 缺字报告、重复码点、坏 ZIP、空字形、包围盒统计 |

> **实现说明**：Flutter 端 ZIP 解码使用 `archive` 包（纯 Dart，Web 可用）；Python 探针使用标准库 `zipfile` 作为交叉验证。

### 2.2 layout（`lib/core/layout/`）

输入：`TextSpec{text, fontRefs, fontSize, letterSpacing, lineSpacing, align, columns, grid, jitter...}` + `PageSpec`  
输出：`LayoutResult{pages: List<PageLayout>}`，每页包含若干 `PlacedGlyph{glyph, transform}`。

- **混排**：按字符遍历；当前字库缺字时，按 `fontRefs` 顺序找下一个含该码点的字体；全缺则记录 `missing` 并渲染占位框。
- **行/页**：按字符宽度（glyph 包围盒宽度 × 字号缩放 + 字距）累积换行；显式换行符强制断行；页满后新建页。
- **多栏/网格**：`columns > 1` 时按列宽与列间距排布；`grid` 用于田字格/米字格纸张，字形居中。
- **随机化**：使用可复现的 `Random(seed)`（工程文件保存 seed，保证重开一致）。
- **单位**：内部毫米；字号以 mm 表示；UI 可切换点数/毫米。

### 2.3 planner（`lib/core/planner/`）

- 输入 `PageLayout` → 输出 `Toolpath{strokes: List<Polyline>, bounds}`。
- 变换顺序：缩放 → 旋转 → 镜像 → 轴交换 → 偏移（与 KDraw"坐标系"配置对应）。
- 笔画排序：默认保持字库笔画顺序；可选最近邻优化（首尾翻转 + 距离贪心），标注"会改变笔顺"。
- 折线化简：RDP，容差默认 0.05 mm；合并共线近点（阈值 `nearDst`）。
- 空走与走笔分别着色；估算时间见 `TimeEstimator`。

### 2.4 protocol（`lib/core/protocol/`）

- `FirmwareDialect`（§5.2 白皮书）——五个实现：`GrblDialect`、`MarlinDialect`、`KatDialect`（继承 Marlin）、`EbbDialect`、`RawDialect`。
- `LineProtocol`：把字节流切成行，映射为 `DeviceEvent`；处理 `ok`/`error:N`/`ALARM`/`Resend:N`/`<...>`/`[MSG]`/`paper ready`。
- `JobStreamer`：状态机 + 字符计数预算 + FIFO 确认队列 + 检查点 + 重发；不依赖传输实现，通过 `send(String)` 与 `onEvent` 驱动。
- `TsigOffCodec`：帧编解码（u16/u32 大端，CRC32 表实现）+ 上传状态机；仅在 `HELLO` 协商后启用。
- 所有方言有表驱动测试（输入动作 → 期望命令；输入行 → 期望事件）。

### 2.5 transport（`lib/core/transport/`）

```dart
abstract class Transport {
  Stream<Uint8List> get bytes;
  Future<void> open(TransportConfig cfg);
  Future<void> write(Uint8List data);
  Future<void> close();
  bool get isOpen;
  String get label;
}
```

| 实现 | 平台 | 说明 |
|---|---|---|
| `MockTransport` | 全部 | 内置设备仿真器；测试/演示默认 |
| `TcpTransport` | IO 平台（Android/iOS/桌面） | `Socket.connect`；`setOption(socketOptionTcpNoDelay, true)` |
| `WebSocketTransport` | 全部（含 Web） | `web_socket_channel`；二进制帧用于 TSIG-OFF |
| `SerialTransport` | Android/桌面 | 条件导入 `flutter_libserialport`；列出端口、115200 8N1 |
| `UdpDiscovery` | IO 平台 | 47808 广播发现；不承载作业 |

> Web 构建：`SerialTransport` 由 `serial_web.dart` 提供 stub，`open()` 抛出 `UnsupportedError('Web 请使用 WebSocket 桥接或 TCP')`；`TcpTransport` 在 Web 上同样由条件导入替换为 stub。UI 在 Web 上只显示可用的连接方式。

### 2.6 应用服务（`lib/core/app/`）

- `DeviceService`：持有 `Transport` + `Dialect` + `LineProtocol` + `JobStreamer`；暴露 `state`、`status`、`events`、`telemetry`；提供 `connect(cfg)`、`handshake()`、`sendRaw()`、`jog()`、`home()`、`penTest()`、`startJob()`、`pause()`、`resume()`、`abort()`。
- `JobService`：把 `Toolpath` 编译为 `List<CommandLine>`；管理队列与历史；断点续写快照。
- `FontRepository`：导入字体 → gfont/tfont 解析 → 缓存元数据 → 存入内存/沙箱；示例字体 `assets/fonts/tsig_demo.gfont` 预载。
- `SettingsStore`：主题、语言、串口偏好、默认速度等（`shared_preferences`）。
- `ProjectStore`：`.tsig` JSON 读写（项目文本、字体引用、页面配置、机器配置）。

## 3. UI 架构

### 3.1 自适应断点

| 宽度 | 导航 | 布局 |
|---|---|---|
| < 640 | 底部 NavigationBar（5 项：创作 / 字库 / 机器 / 工具箱 / 更多） | 单栏；创作台底部抽屉参数；机器页纵向卡片 |
| 640–1024 | NavigationRail + 内容 | 创作台左预览右参数；工具箱 3 列 |
| > 1024 | NavigationRail（可折叠）| 创作台三栏：左资产/字体、中预览、右属性；工具箱 4–6 列；机器页控制台并排 |

### 3.2 设计系统

- 颜色：`ink #15120E`、`paper #F6F1E7`、`gold #C9A227`、`cinnabar #C2402A`、`jade #3F6B5A`（状态成功/警告用）。
- 字体：标题 `Noto Serif SC`（系统回退），正文系统无衬线；数字等宽 `monospace`（G-code 控制台）。
- 圆角：16（卡片）/ 12（按钮）；细描边 1px gold@20%；宣纸纹理仅装饰层，不干扰阅读。
- 图标：模块入口用 Lawnicons SVG（`assets/icons/lawnicons/`），动作按钮用 `font_awesome_flutter`，工具细项用 `material_design_icons_flutter`；统一 `IconBadge` 容器。
- 深色模式：默认跟随系统；墨黑底 + 金线；浅色为宣纸底 + 墨字。

### 3.3 工具注册表（包罗万象的关键）

```dart
class ToolEntry {
  final String id, title, subtitle, group;
  final IconSpec icon;       // lawn / fa / mdi
  final List<String> keywords; // 搜索
  final WidgetBuilder builder;
  final bool experimental;
}
```

- `ToolboxRegistry.all` 汇总所有工具；工具箱页按 `group` 分组 + 搜索框；桌面端额外支持 `Ctrl/Cmd+K` 快捷启动。
- 新增工具只需在 `features/toolbox/tools/` 添加一个文件并注册；无需改导航。

## 4. 数据与持久化

- `MachineProfile` JSON：`id/name/firmware/transport/baud/host/port/pen{...}/geometry{invertX,invertY,swapXY,offsetX,offsetY}/speeds{draw,jog,z}/startGcode/endGcode`。
- 字体：`fonts/<hash>.gfont|.tfont` + `fonts/index.json`（名称、作者、版本、字形数、导入时间）。
- 作业历史：`history.json`（最多 200 条，文本截断）；日志可选写 `logs/`.
- Web：`shared_preferences`（localStorage）+ 内存字体表；无文件系统 API；用户通过文件选择器导入。
- 所有路径使用 `path` 拼接并限制在应用目录；禁止 `..` 越界。

## 5. 构建与 CI

| 工作流 | 触发 | 内容 |
|---|---|---|
| `decompile.yml` | 手动 / 修改 `samples/` 或 workflow | apktool → Android 模拟器 + Frida `frida-dexdump` → jadx → artifact；摘要写 `analysis/SUMMARY.md` |
| `flutter-ci.yml` | push / PR | `flutter analyze`、`flutter test`、build web + linux + apk；上传 artifact；main 分支发布 Pages 演示 |
| `release.yml`（可选） | tag | 构建并创建 GitHub Release |

## 6. 测试策略

- 单元：gfont 样本解析（真实 v5/v6 文件不随应用发布，测试跳过若无样本）、TEA 往返、字形编解码、GRBL/Marlin 命令编译、`LineProtocol` 表驱动、字符计数预算、检查点续写。
- Widget：工具箱搜索、创作台参数变更、机器页按钮状态。
- 端到端：`MockTransport` 注入 `error`/`Resend`/`Alarm`，验证状态机与恢复。

## 7. 路线图对应

功能总表（`docs/FEATURES.md`）中的 ◐ 项在后续迭代补齐；新增模块必须遵守 §1.1 依赖规则，并在 `docs/ARCHITECTURE.md` 登记契约。
