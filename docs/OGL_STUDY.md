# OGL（OhGithubLost）深度研究：层桥架构、设计思想与 UI 精致度

> 研究对象：`OGL-Teams/OhGithubLost`（v28.5.0 文档基线，2026-12-20）
> 目的：为 TSIG 的分层重构建立可执行的参考，不复制业务，只学习方法论。

## 1. 五层架构与“层桥”

OGL 把整个应用切成五层，依赖只能**向下**：

```
surface (L3)  ──► domain (L2) ──► base (L1) ──► kernel (L0)
     │                 │                │
     └──────────► platform（平台判定与能力门面）◄──┘
```

| 层 | 目录 | 职责 | 代表符号 |
|---|---|---|---|
| kernel L0 | `lib/kernel/` | 契约、DI、模块总线、启动信任链、日志接口 | `OgLModule` · `ModuleDescriptor` · `KernelContext` · `KernelBridgeRegistry` · `KernelDi` |
| platform | `lib/platform/` | 平台识别与平台能力（窗口、音频、权限网关） | `ogLDetectPlatform()` · `window_*` |
| base L1 | `lib/base/` | 网络、磁盘、缓存、DNS 实现 | `NetTransport` · `NetBridge` · `DiskKv` · `RepositoryCache` · `OgLStorage` |
| domain L2 | `lib/domain/` | GitHub API、下载、文件写回等业务逻辑 | `GhClient` · `GhApi` · `DomainBridge` · `IxDownload` |
| surface L3 | `lib/surface/` | 页面、控件、主题、交互编排 | `SurfaceBridge` · `view/` · `controller/` · `pages/` |

**桥（Bridge）的角色**：每层只有一个公开入口（`*bridge.dart`），负责把下层能力接入本层。上层拿到的是桥，不是下层的实现类。

- `BaseBridge`：把 net / disk / cache / DNS 等底座能力收口；
- `DomainBridge`：把 API、下载、文件服务收口给展示层；
- `SurfaceBridge`：把 `DomainBridge`、`OgLSettingsController`、主题编译、存储探测、子门面（下载/网络/存储）收口给页面。
- 桥是**装配入口**：`SurfaceBridge` 需要 base 的某个能力时，不让 surface 直接 import base，而是由装配根注入闭包（`storageProbe`、`storageRoot`、`runtimeGateSnapshotOf`）。

**模块引导**：`OgLModule` 在 `KernelContext` 里注册服务与桥；`ModuleDescriptor` 声明 `id / layer / version / requires / provides`，内核按依赖拓扑调用 `onRegister → onStart`，启动失败按逆序 `onStop` 回滚。模块 ID 必须 `<layer>.<name>`，且启动前做命名/重复/缺依赖/成环校验。

**契约先于实现**：`GhClient` 依赖 L0 的 `NetTransport` 契约，`GhApi` 依赖 `ConsistencyCache` 契约；base 的实现只经装配根注入。这样 domain 不再认识 base 的具体类，替换成本被限制在装配根。

**CI 门禁**：`layer_audit.py --fatal` 检查依赖方向；`contract_audit.py` 禁止白名单外的平台判定；`surface_audit.py` 检查 L3 内部；`gate_of_gates` 对门禁自身做元验证。例外必须登记且可归零。

## 2. L3 展示层的二级架构：视觉与交互分离

`surface/` 再分四子层：

| 子层 | 目录 | 只负责 | 硬性禁止 |
|---|---|---|---|
| **view** | `surface/view/` | 长相（令牌、主题、动效、组件、骨架） | 业务、`SurfaceBridge`、controller、导航、弹窗、SnackBar、持久化 |
| **controller** | `surface/controller/` | 怎么响应（异步状态机、分页、通知中心、设置控制器、守卫、格式化规则） | pages；不得实例化 view 的 Widget |
| **core** | `surface/core/` | 两个子层共用的最小内核（i18n） | 反向依赖 |
| **pages** | `surface/pages/` | 装配：注入桥、绑定控制器、选视觉件 | ≥3 步业务流程直接写在页面 |

依赖：

```
pages → controller → view → core
pages → view
controller ↛ pages      （controller 不认识页面）
view ↛ controller       （视觉层不认识交互层，单向）
```

**依赖倒置范例**：视觉件需要提示用户时，不直接调用通知中心，而是暴露 `onInvalidLink` 之类回调，由页面接线；需要弹选择框时，弹窗函数放 controller，视觉件只留 `onPick` 回调。

**判断口诀**：删掉一个文件，丢的是“长相”进 view；丢的是“行为”进 controller；丢的是“接线”进 pages。

**迁移路线**：先建目录与令牌 → 迁视觉件 → 拆 `async.dart` 为 `AsyncController`（controller）与四态渲染（view）→ 页面挂桥、流程下沉 → 豁免清零并纳入总门禁。每批独立提交、独立 CI、可回滚。

## 3. 设计思想总结

1. **逻辑先行，界面在后**：业务规则在 domain，交互状态机在 controller，视觉只是在最后一步消费状态。UI 重写不伤业务逻辑。
2. **单一装配根**：每层只有一个桥；跨层只经桥与类型门面。页面 import 不到服务类，从物理上阻止“顺手拿一个 API”。
3. **依赖只能向下**：上层依赖下层抽象；下层不认识上层。平台的差异只在 platform 层裁决。
4. **契约先于实现，能力后注入**：L0 定义契约，L1 实现，装配根注入；测试以接口 + 内存实现替代真实依赖。
5. **失败要显形**：不吞异常；用类型表达失败；外部数据反序列化永不抛异常，坏数据夹紧回默认并记录。
6. **数据无价，缓存可丢**：草稿/用户内容不能被“清缓存”误删；切换账号必须清缓存并防止跨账号串台。
7. **资源有界**：日志、缓存、并发、重试次数都有上限；页面不预建不可见控件。
8. **动效是质量刻度，不是开关**：降档降质量，不砍功能；系统减少动效/用户设置统一收敛成一个 effective level。
9. **文档与代码同构**：文档引用的符号必须真实存在；不实断言必须修正；历史勘误留在注释里。
10. **门禁 > 人情**：分层、状态、触控、i18n、动效都有脚本；审计发现“定义层用好、消费层没收编”是最大残留根因——所以门禁要查消费层，不只看有没有令牌。
11. **保守实现**：不确定的地方选择可解释、可测试、可回滚的实现；不做“看起来聪明”的魔法。
12. **可访问性与文案是功能**：触控目标、对比度、语义标签、错误提示“发生什么 + 能做什么”，不是发布前的装饰。

## 4. UI 精致度：OGL 做到了什么

**体系层面（真正的精致来自约束，而不是像素）：**

- **纯 MD3 单一权威**：所有颜色来自 `ColorScheme` 或 `OgLSemanticColors`；形状走 `OgLRadius` 的 4/8/12/16/28 刻度；字号走 `textTheme`，禁止裸 `fontSize`；禁止 `BackdropFilter`/`ShaderMask`/`CustomPainter` 自绘；禁止磨砂玻璃、iOS 连续圆角等跨体系语言。
- **主题编译收口**：`SurfaceBridge.themeFor()` 是唯一主题编译入口，按（明暗、种子色、密度、动效档、界面字体、动态配色整份哈希）缓存 `ThemeData`，避免每个开关重建整个 `MaterialApp`。
- **动态配色与对比度**：`DynamicColorBuilder` 取系统 Material You；按已解析明暗选 light/dark scheme；高对比角色、`outline` 只做交互边界、`outlineVariant` 只做装饰；语义色按明暗分别校验对比度。
- **窗口尺寸类**：<600 底部 `NavigationBar`，600–1200 `NavigationRail`，≥1200 展开 rail 与多栏；固定 720 限宽下沉到内容层；侧栏有 `SafeArea` 与正确的 groupAlignment。
- **六态矩阵**：empty / loading / failure / offline / stale / disabled，每态只有一个主动作；失败可重试、空态给 CTA；加载有骨架且保持布局稳定；离线不遮内容。
- **动效分档**：`OgLMotionScope` + `disableAnimations` 统一门控；系统“减少动效”或用户设置都会把 `motionLevel` 归零；页面转场用 `OgLMotion.pageTransitions(level)`；触感作为 Reduce Motion 的等价替代。
- **密度与触控**：密度档位可调；行高不塌缩；48dp 最小触控目标；`ListTile`/`NavigationBar` 选中态统一令牌。
- **无障碍与文案**：图标按钮必带 tooltip 与 Semantics；文字缩放夹紧 0.85–3.2；状态用图标 + 文字双通道，不裸用颜色；错误信息用户化，堆栈只进日志。

**审计暴露的真实差距（值得警惕）：**

- `UI_AUDIT_V2`（v15）结论：旧的 61 条确证闭环率严格只有 29.5%；新增 P0×2、P1×28、P2×25；一句话判词是“基础设施建好了（令牌/骨架件/图标层/notifier/档位表），但存量调用点大面积没收编”——**看得见、点得到，但走不完**。
- 具体症状包括：空态 CTA 是 `onPressed: null` 的假按钮；40 处裸 `OutlineInputBorder()` 绕过主题；16 处裸转圈没有骨架；29 处裸 `Icons.*` 未收编；39 处路由没接动效档；4 处空态无 CTA；错误仍只在 SnackBar 而不在字段旁；切 tab 连点方向错乱；`reduce-motion` 对页级转场无效。
- 结论：**UI 精致度 = 设计系统覆盖率 × 消费点收编率 × 审计闭环率**。只做大标题、玻璃或漂亮截图不叫精致；每个状态、每个输入、每个错误都能被用户走完，才叫精致。

## 5. 映射到 TSIG 的重构决定

| OGL 机制 | TSIG 对应落点 |
|---|---|
| kernel `contracts` + `OgLModule` + `KernelBridgeRegistry` | `lib/kernel/{contracts,module,di,kernel}.dart` |
| base 桥（KV / blob / net） | `lib/base/{base_bridge.dart,disk/*,net/*}` |
| platform 门面 | `lib/platform/platform.dart` |
| domain 桥与仓储 | `lib/domain/{domain_bridge.dart,font,layout,protocol,machine,projects,settings}` |
| surface 桥 + 子层 | `lib/surface/{surface_bridge.dart,types.dart,core/dto.dart,view,controller,pages}` |
| 契约先于实现 | `KeyValueStore` / `BlobStore` / `Transport` / `TransportFactory` 定义在 kernel，base 实现；domain `DeviceService` 注入传输工厂 |
| 类型门面 | `surface/types.dart` 与 `surface/core/dto.dart` 只导出 DTO/枚举，隐藏服务与仓储 |
| 视觉/交互分离 | 视图组件在 `surface/view`；反馈弹层在 `surface/controller/feedback.dart`；页面在 `surface/pages` |
| L3 门禁 | `tools/layer_audit.py`、`tools/surface_audit.py` 纳入 CI |
| 真实持久化 | 设置 / 工作区 / 工程 / 字库索引与二进制落盘，启动恢复 |
| 去掉假控件 | 设置页只保留真实生效项；工程页的“初始化”假加载已删除 |

## 6. 下一步（按 OGL 节奏分步）

1. ✅ 层目录、kernel/base/domain/surface 桥、模块拓扑、DTO 门面。
2. ✅ 设置 / 工作区 / 工程 / 字库 持久化与控制器接线。
3. ⏳ 页面流程下沉 controller：字体导入/删除、机器连接权限引导、工程命名对话框。
4. ⏳ 视觉层收编：清掉剩余非 MD3E 写法，补全六态与可访问性回归。
5. ⏳ 平台层：Android Manifest、USB/网络权限网关、平台能力抽象。
6. ⏳ 协议证据：真机抓包、硬件在环、TSIG-OFF 真实编解码。
7. ⏳ 42 个子代理审计：3 检 + 3 修 × 7 批，以“实际可用”为唯一标准。
