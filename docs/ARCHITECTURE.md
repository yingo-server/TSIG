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
│ serial_io.dart (flutter_libserialport)  ·  transport_stub.dart (非 IO 平台回退)        │
│ file_io.dart (file_selector)            ·  log_io.dart (沙箱文件)                      │
└─────────────────────────────────────────────────────────────────────────────────────┘
```

### 1.1 依赖规则（禁止反向依赖）

- `features/*` 可以依赖 `core/app` 与 `core/models`；不得直接 import `transport` 实现。
- `core/protocol` 不得 import `flutter/*`；不得 import `transport` 实现，只依赖 `Transport` 接口与 `DeviceEvent`。
- `core/gfont`、`core/planner`、`core/layout` 不得依赖 `protocol`。
- 平台适配文件只能被 `transport/factory.dart` 通过**条件导入**引用（非 IO 平台不打包 `dart:io` 串口实现）。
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

> **实现说明**：Flutter 端 ZIP 解码使用 `archive` 包（纯 Dart）；Python 探针使用标准库 `zipfile` 作为交叉验证。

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
| `WebSocketTransport` | 全部原生平台 | `web_socket_channel`；二进制帧用于 TSIG-OFF |
| `SerialTransport` | Android/桌面 | 条件导入 `flutter_libserialport`；列出端口、115200 8N1 |
| `UdpDiscovery` | IO 平台 | 47808 广播发现；不承载作业 |

> 非 IO 平台（如测试环境）由 `transport_stub.dart` 提供回退：`open()` 抛出 `TransportException`；原生平台使用真实 TCP/串口实现。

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
- 所有路径使用 `path` 拼接并限制在应用目录；禁止 `..` 越界。

## 5. 构建与 CI

| 工作流 | 触发 | 内容 |
|---|---|---|
| `decompile.yml` | 手动 / 修改 `samples/` 或 workflow | apktool → Android 模拟器 + Frida `frida-dexdump` → jadx → artifact；摘要写 `analysis/SUMMARY.md` |
| `flutter-ci.yml` | push / PR | `flutter analyze`、`flutter test`、build linux + android + windows + macos；上传构建 artifact |
| `release.yml`（可选） | tag | 构建并创建 GitHub Release |

## 6. 测试策略

- 单元：gfont 样本解析（真实 v5/v6 文件不随应用发布，测试跳过若无样本）、TEA 往返、字形编解码、GRBL/Marlin 命令编译、`LineProtocol` 表驱动、字符计数预算、检查点续写。
- Widget：工具箱搜索、创作台参数变更、机器页按钮状态。
- 端到端：`MockTransport` 注入 `error`/`Resend`/`Alarm`，验证状态机与恢复。

## 7. 路线图对应

功能总表（`docs/FEATURES.md`）中的 ◐ 项在后续迭代补齐；新增模块必须遵守 §1.1 依赖规则，并在 `docs/ARCHITECTURE.md` 登记契约。

---

## 九、MD3E 展示层（UI 架构）

> 设计系统：**Material Design 3 Expressive only**（`material_ui` 1.14.0，`ThemeData.useMaterial3 + Typography.material2025 + StyleVariant.material3Expressive`）。

### 9.1 目录

| 目录 | 行数（约） | 职责 |
|---|---|---|
| `lib/ui/tokens/` | 500 | MD3E 间距 4/8/12/16/24/32、形状 4/8/12/16/28/pill、动效时长、窗口尺寸类（compact/medium/expanded/large/extraLarge）、色调映射 `TsigTones`（primary/secondary/tertiary/error → neutral/primary/secondary/tertiary/success/warning/info/danger） |
| `lib/ui/motion/` | 250 | `TsigMotion`（`Springs.expressive*`、`Easing.emphasized*`、`FadeForwardsPageTransitionsBuilder`）、`TsigReveal`、`TsigStaggeredReveal`、`TsigPressable`、`TsigFadeSwitcher` |
| `lib/ui/foundation/` | 700 | `TsigCard`（filled/outlined/elevated/tonal）、`TsigSectionCard`、`TsigPill`、`TsigStatCard`、`TsigMetricGrid`、`TsigEmptyState`/`TsigErrorState`/`TsigLoadingState`、`TsigProgressRow`、`TsigKeyValueList`、`TsigBanner`、`TsigActionTile`、`TsigListCard`；`TsigFilledButton`/`Outlined`/`Text`/`Elevated`、`TsigIconAction`、`TsigFab`、`TsigButtonBar` |
| `lib/ui/inputs/` | 500 | `TsigTextField`、`TsigSearchField`（MD3 `SearchBar`）、`TsigSliderField`、`TsigNumberField`、`TsigDropdownField`、`TsigSwitchField`、`TsigCheckboxField`、`TsigSegmentedField`、`TsigFilterChipBar`、`TsigFormSection`、`TsigChoiceTile` |
| `lib/ui/feedback/` | 250 | `showTsigSnack`（tone SnackBar）、`showTsigConfirmDialog`、`showTsigSheet`（28 dp 圆角 + drag handle）、`showTsigLoadingDialog`、`TsigInlineAlert` |
| `lib/ui/layout/` | 400 | `TsigPageScaffold`、`TsigContentFrame`、`TsigResponsiveBuilder`、`TsigPageHeader`、`TsigBreadcrumbs`、`TsigTabBody`、`TsigBottomActionBar`、`TsigIconBox`、`TsigToolbarAction` |
| `lib/ui/data/` | 500 | `TsigCodeBlock`、`TsigLogView`、`TsigMeterRow`、`TsigBarMeter`、`TsigStepBar`、`TsigTimeline`、`TsigDataTable`、`TsigTagList`、`TsigTelemetryTile` |
| `lib/ui/components/` | 480 | `TsigChoiceFilter`、`TsigPropertyRow`、`TsigSectionHeader`、`TsigStepperField`、`TsigNotice`、`TsigToggleCard`、`TsigProgressRibbon`、`TsigDateChip`、`TsigPagerBar`、`TsigTagChips`、`TsigPropertyList` |
| `lib/ui/charts/` | 700 | `TsigHorizontalBars`、`TsigRatioMeter`、`TsigHistogram`、`TsigStackedBar`、`TsigSparkline`、`TsigStatusMatrix`、`TsigKpiRow`、`TsigComparisonRow`、`TsigBreakdownList`、`TsigMetaChips`、`TsigMetricsCard`、`TsigStateDot`（全部基于 Material 容器与进度条，无 `CustomPainter`） |
| `lib/ui/domain/` | 150 | `GlyphView`、`GlyphStrokePainter`（字形数据渲染，不是 UI 装饰）、`MissingGlyphBox` |

### 9.2 页面

| 页面 | 位置 | 主要 MD3E 组件 |
|---|---|---|
| 首页 Dashboard | `features/home/home_page.dart` | Hero 渐变容器（primaryContainer / 28 dp）、MetricGrid、Quick actions、Studio snapshot、System snapshot、StepBar、Timeline |
| 创作台 Studio | `features/studio/` | 自适应双栏（Inspector 400 dp）、页面预览（InteractiveViewer）、4 个面板（字体/排版/页面/输出）、SegmentedButton、Slider 组 |
| 字库工坊 FontLab | `features/fontlab/` | 字库列表、元数据卡、字形预览网格、`FontSpecimenPage`（单字样张 + 短句样张 + 结构直方图） |
| 机器控制 Machine | `features/machine/` | 连接表单、遥测 MetricGrid、点动九宫格、控制按钮组、控制台 `TsigLogView`、`DiagnosticsPage`（自检/建议/吞吐/报告） |
| 工具箱 Toolbox | `features/toolbox/` | Search bar、分类 ChoiceChip、按分类分组的响应式工具卡网格（~420 件工具） |
| 作品工程 Projects | `features/projects/` | 工程列表、保存/载入/复制/删除、预览缩略 |
| 设置 Settings | `features/settings/` | 7 个分类页（常规/外观/创作台/机器/协议/数据/关于）、色彩角色卡、表面色阶示例、滑块与开关组 |
| 指南与文档 Guides | `features/guides/` | Onboarding 4 屏 PageView、协议白皮书、gfont 规范、品牌 MD3E、更新记录、许可 |
| 更多 More | `features/more/` | 工作区摘要、设计系统入口、文档索引、帮助入口 |

### 9.3 规则（强制）

1. **只使用 Material 3 Expressive**：所有颜色来自 `ColorScheme` 或 `TsigTones`；任何页面不得写裸 `Color(0x…)`、`Colors.*`。
2. **只使用 MD3E 形状**：`TsigShapes` 的 4/8/12/16/28/pill 刻度；所有按钮为 `StadiumBorder()`，弹层 28 dp。
3. **只使用 MD3E 字阶**：`textTheme.*` 或 `*Emphasized` 变体；不写裸 `fontSize`。
4. **只使用 MD3E 动效**：`Springs.expressive*` / `Easing.emphasized*`；页面转场 `FadeForwardsPageTransitionsBuilder`；禁止隐式 `Animated*` 绕过分档。
5. **不使用自定义装饰绘制**：`lib/ui/**` 不允许 `CustomPainter`（唯一例外是 `GlyphStrokePainter` 与 `PagePreview`，用于字体字形 / 页面缩略数据渲染）。
6. **响应式**：`TsigBreakpoints`（600/840/1200/1600）→ `NavigationBar` / `NavigationRail` / 双栏 / 多栏。
7. **无障碍**：图标按钮必须具备 tooltip；触控目标 ≥ 48 dp；状态不仅用颜色表达（同时带文字/图标）。
8. **可访问文案**：错误提示说明“哪一步没成 + 下一步能做什么”。

### 9.4 代码规模

- Flutter 总计约 **40,000 行**（68 个 Dart 文件）。
- UI 层（`lib/ui` + `features` + `app` + `widgets` + `data`）约 **36,000 行**。
- 工具箱总数约 **420 件**：内置页面（纸张/模板/文本统计/字库体检/字形画廊/字体对比/G-code 分析/轨迹模拟/时间估算/笔画排序/分块/单行检查/TSIG-OFF/作业摘要/单位/坐标/固件矩阵/笔控预设/轴校准/快捷键/FAQ/关于/组件画廊/主题角色/字阶/动效实验室/图标参考/术语表/技巧/G-code 完整速查/字体样张/诊断/工程/设置/指南）+ 生成式计算器/参考速查/核对清单。
