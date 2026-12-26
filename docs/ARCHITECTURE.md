# TSIG 架构 v2（分层 · 桥 · 单一装配根）

> 状态：2026-12-25 起生效，取代 v1（`core/features/ui` 扁平结构）。
> 参考：OGL 五层架构与 L3 四子层（见 `docs/OGL_STUDY.md`）。

## 1. 目标

1. **逻辑先行，界面在后**：领域规则、持久化、协议、排版只存在于下层；界面只是状态消费者。
2. **依赖单向**：`surface → domain → base → kernel`；`platform` 可被任意层依赖，仅依赖 kernel。
3. **层桥唯一入口**：每层只注册一座桥；跨层只经桥或类型门面。
4. **可验证**：`tools/layer_audit.py` 与 `tools/surface_audit.py` 在 CI 中强制依赖方向与展示层子层规则。
5. **可恢复**：持久化/解析失败不阻断启动；坏数据宽容回落并记录；用户数据（文本/工程/字库）落盘。

## 2. 分层总览

```
lib/
├── main.dart                 # 组合根：Kernel + 模块 boot → 取 SurfaceBridge → runApp
├── kernel/                   # L0 契约 / 模块生命周期 / DI / 桥注册表
│   ├── contracts.dart        # KeyValueStore, BlobStore, Transport, TransportConfig
│   ├── module.dart           # ModuleLayer, ModuleDescriptor, KernelContext, TsigModule
│   ├── di.dart               # KernelDi, KernelBridgeRegistry
│   └── kernel.dart           # 拓扑 boot / 回滚 / BootReport
├── platform/                 # 平台判定与能力门面（defaultTargetPlatform 唯一出处）
│   └── platform.dart
├── base/                     # L1 底座实现
│   ├── base_bridge.dart      # BaseBridge + BaseModule
│   ├── disk/kv_store.dart    # SharedPreferencesKv / MemoryKv
│   ├── disk/blob_store.dart  # FileBlobStore（应用支持目录）/ MemoryBlobStore
│   └── net/                  # transport 实现（TCP / WebSocket / Serial / Mock）
├── domain/                   # L2 领域
│   ├── domain_bridge.dart    # DomainBridge + DomainModule
│   ├── font/                 # gfont / tfont / FontRepository
│   ├── layout/               # 排版引擎、路径规划
│   ├── protocol/             # 方言、机器模型、JobStreamer
│   ├── machine/              # DeviceService（传输工厂由桥注入）
│   ├── projects/             # TsigProject + ProjectRepository
│   └── settings/             # TsigSettings / 工作区快照 / Repository
└── surface/                  # L3 展示层
    ├── surface_bridge.dart   # SurfaceBridge + SurfaceModule（展示层装配根）
    ├── types.dart            # 类型门面：仅导出 DTO/枚举
    ├── core/dto.dart         # 视觉/交互共用的 DTO 门面
    ├── controller/           # Workspace / Settings / Projects / Async / feedback 通知
    ├── view/                 # 纯视觉：theme / tokens / motion / foundation / inputs / data / components / charts / catalogs / domain 渲染
    └── pages/                # 页面装配（home / studio / fontlab / machine / toolbox / projects / settings / guides / more）
```

## 3. 依赖规则（CI 强制）

| 层 | 允许依赖 | 禁止 |
|---|---|---|
| kernel | kernel | 任何上层、Flutter UI |
| platform | kernel、platform | base/domain/surface |
| base | kernel、platform、base | domain/surface |
| domain | kernel、platform、domain | base（唯一例外：`domain_bridge.dart` 装配根）、surface |
| surface | surface 内部各自规则 | kernel、base、domain 实现 |

**surface 内部：**

```
pages → controller → view → core
pages → view
controller ↛ pages
view ↛ controller / pages / surface_bridge / types
pages ↛ domain 实现（只经 types.dart / SurfaceBridge / controller）
```

门禁命令：

```bash
python3 tools/layer_audit.py --fatal
python3 tools/surface_audit.py --fatal
```

## 4. 内核与模块引导

- `main.dart` 只做三件事：`Kernel([BaseModule(), DomainModule(), SurfaceModule()]).boot()` → `SurfaceBridge.of(kernel.bridges)` → `runApp(TsigApp(bridge: bridge))`。
- `ModuleDescriptor` 要求 `id = <layer>.<name>`，必填 `version / description`；内核做重复 ID、缺依赖、成环检查，并按 `requires` 拓扑调用 `onRegister → onStart`；启动异常时逆序 `onStop` 回滚已启动模块。
- 模块只通过 `KernelContext.bridges` 取下层桥，不直接 new 其他层实现。
- `KernelBridgeRegistry` 每层一个键：`base` / `domain` / `surface`。

## 5. 层桥

### 5.1 BaseBridge

- 暴露 `kv`（`SharedPreferencesKv`，失败回落 `MemoryKv`）、`blobs`（`FileBlobStore` → 应用支持目录，失败回落 `MemoryBlobStore`）、`durable` 标记、`createTransport(kind)`、`listSerialPorts()`。
- 上层不 import `shared_preferences` / `path_provider` / transport 实现，只拿到 `KeyValueStore` / `BlobStore` / `TransportFactory` 契约。

### 5.2 DomainBridge

- 聚合四个仓储：`fonts`（字库索引 + 二进制解析/保存）、`projects`（工程 JSON 数组）、`settings`（用户设置 JSON）、`workspace`（文本/页面/排版/机器快照）。
- 领域服务不依赖 Flutter UI；`DeviceService` 通过构造参数注入 `TransportFactory`（来自 base），不再 import base 的工厂实现。
- `DomainBridge.diagnostics` 为启动/关于页提供可观测摘要。

### 5.3 SurfaceBridge

- 持有并暴露三个控制器：`settings`（`SettingsController`）、`workspace`（`WorkspaceController`）、`projects`（`ProjectsController`），以及 `domain`（只供桥内部转发，不暴露给页面直调）与 `durable`。
- `themeFor(brightness)` 是主题编译入口（MD3E seed + contrast）；`brightnessFor(system)` 解析主题模式。
- `loadAll()` 在 `onStart` 依次加载设置 → 同步自动保存开关 → 并行加载工作区与工程。
- 页面通过 `Provider<SurfaceBridge>` 与各控制器 Provider 使用；不直接触碰仓储。

### 5.4 类型门面

- `surface/types.dart` 只导出 DTO / 枚举 / 异常：`LoadedFont`、`GFont*`、`PageSpec`、`TextSpec`、`LayoutResult`、`Toolpath`、`MachineProfile`、`TsigProject`、`TsigSettings` 等，隐藏 `FontRepository` / `ProjectRepository` / `SettingsRepository` 实现。
- `surface/core/dto.dart` 供视觉层渲染使用（`GlyphView`、`PagePreview`）。

## 6. L3 展示层（view / controller / core / pages）

| 子层 | 职责 | 规则 |
|---|---|---|
| view | 纯视觉：主题、令牌、动效、组件、图表、目录数据 | 不 import controller/pages/bridge/types；不弹窗、不持久化、不导航 |
| controller | 状态与流程：工作区、设置、工程、异步状态机、反馈通知 | 不 import pages；不实例化视觉 Widget；只经 `DomainBridge` 访问领域 |
| core | 共享 DTO 门面 | 仅类型导出 |
| pages | 装配：读取控制器、选视觉件、调用控制器方法 | 禁止直接 import domain/base/kernel；业务流程 ≤3 步，超出的下沉 controller |

**依赖倒置**：`surface/controller/feedback.dart` 承载 SnackBar/Dialog/Sheet 的调用（交互层）；视觉层的 SnackBar/Dialog 组件本身不调用 `Navigator`/`ScaffoldMessenger`。当前 `surface/view/feedback/` 目录已清空并移除。

## 7. 领域模块

| 模块 | 内容 | 证据 |
|---|---|---|
| 字库 | gfont v3–v8 + `enjoy` 解析、TEA-CBC、ZIP 字形、贝塞尔展平、写回；tfont 随机访问字体 | 单测 + 5 个真实 KDraw 样本（v5/v6，6728–12806 字形） |
| 排版/路径 | `LayoutEngine`（字号/行距/分栏/分页/格子/抖动）、`PathPlanner`（最近邻排序、抽稀） | 单测 |
| 协议 | `FirmwareDialect` 契约：GRBL / Marlin / K_AT / EBB / Raw；行解析、字符计数、JobStreamer；TSIG-OFF/1 帧编解码（16B 头、CRC32、JOB_CHUNK/STATUS/ACK/HELLO、流式拆帧） | 模拟器 + 40 项本地单测（含 8 项 TSIG-OFF）；**缺真机抓包与设备端实现证据** |
| 机器 | `DeviceService` 状态机、握手、状态轮询、点动、暂停/恢复 | 单测 + Mock；真机待验证 |
| 工程 | `TsigProject` 编码（v1 文本格式）+ JSON 数组存储 | 控制器落盘 |
| 设置/工作区 | `TsigSettings`、`WorkspaceSnapshot` JSON 存储，坏数据回落默认 | 控制器落盘 |

## 8. 持久化与恢复

| 数据 | 位置 | 失败策略 |
|---|---|---|
| 设置 | KV `tsig.settings.v1` | 读取失败回落默认；写入失败 `lastError` 显示在设置页 |
| 工作区 | KV `tsig.workspace.v1` | 读取失败回落默认；写入失败 `lastPersistError` 显示 |
| 工程 | KV `tsig.projects.v1`（v1 编码串数组） | 损坏条目跳过；写失败控制器 `lastError` |
| 字库索引 | KV `tsig.fonts.v1` | 缺失文件/解析失败逐条警告，不阻断启动 |
| 字库二进制 | `FileBlobStore`（应用支持目录） | 写临时文件再 rename；失败回落内存并标记 `durable=false` |
| 内置演示字库 | `assets/fonts/tsig_demo.gfont` | 解析失败 `lastError` 提示 |

## 9. 门禁与测试

- CI：`flutter analyze --no-fatal-infos --no-fatal-warnings`、`flutter test`、`python3 tools/layer_audit.py --fatal`、`python3 tools/surface_audit.py --fatal`。
- 单元测试（35 项，本地全通过）：gfont/TEA/tfont、排版分页、路径规划、方言编译、行解析、字符计数预算、line-ack 发送；TSIG-OFF 帧/CRC/流式拆帧/CHUNK/STATUS/ACK/HELLO；仓储持久化与控制器流程；内核模块拓扑/回滚；DeviceService Mock 端到端作业/告警/重连与权限拒绝不重试；MD3E 主题冒烟。
- 待补：真机协议抓包、硬件在环、Android 真机 USB 权限弹窗与实操验证。

## 10. 尚待完成（诚实清单）

1. ~~**Android 平台工程与权限**~~（已落地）：平台工程已入库；`INTERNET`、`ACCESS_NETWORK_STATE`、`USB_HOST` 特性、`device_filter.xml`、`usb_serial` 运行时 USB 权限请求与拒绝提示；macOS 沙盒网络/文件权限；iOS 本地网络说明。
2. **平台层能力**：存储路径、权限网关、窗口能力的平台实现注入（当前仅平台判定门面 + Android USB 传输）。
3. **协议会话层**：TSIG-OFF 帧编解码与单测已完成；待补：帧会话状态机（窗口/重传/作业生命周期）与传输层二进制帧接入；真机 GRBL/Marlin/K_AT/EBB 抓包与断点续写集成测试。
4. **页面流程下沉**：机器权限引导、字库删除确认、工程命名对话框等仍部分留在页面。
5. **视觉收编与回归**：全局扫描裸色/裸字号/裸圆角；补 Golden/小屏溢出测试；清理重复工具与 200+ 生成式计算器的信息架构。
6. **42 子代理审计**：3 检 + 3 修 × 7 批，以“实际可用”而不是“能构建”为验收。
