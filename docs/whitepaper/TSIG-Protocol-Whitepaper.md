# TSIG 通信协议白皮书

**TSIG · Transmuting Stone into Gold —— 点石成金**

| 项目 | 内容 |
|---|---|
| 文档编号 | TSIG-PROTO-001 |
| 版本 | 1.0.0 |
| 状态 | 稳定草案（Stable Draft） |
| 适用对象 | 写字机 / 笔式绘图机 / CNC 雕刻机上位机、固件、桥接器、模拟器 |
| 关键词 | GRBL、Marlin、K_AT、EBB、gfont、KDraw、流式发送、字符计数、断点续写、TSIG-OFF |
| 参考实现 | `app/lib/core/protocol/`、`app/lib/core/transport/`、`tools/sim_device.py` |

---

## 摘要

写字机上位机的"通信"常被误解为"把 G-code 一行行发出去"。实际上，一条完整的书写作业要跨越**字体解码—排版—路径规划—命令方言—传输—流控—固件运动规划**七层。TSIG 把这些层拆成可替换模块：上层只产生方言无关的*机器动作*（Machine Action），由**固件兼容层**编译成 GRBL / Marlin / K_AT / EBB / Raw 命令，再由**流式发送器**用确认窗口驱动传输。

本白皮书给出：

1. 一套**统一的分层协议模型**（TSIG Reference Model），明确每层的职责、边界与错误语义；
2. **GRBL 为一等公民**的方言规范，以及 Marlin、K_AT（奎享自动换纸主板）、EBB（AxiDraw/EiBotBoard）的兼容映射；
3. 面向高延迟链路（Wi-Fi / 蓝牙 / 串口桥）的 **TSIG-OFF 二进制作业协议**（可选扩展，向后兼容逐行模式）；
4. 字符计数流控、自适应 ACK 窗口、断点续写、错误注入与一致性测试方法；
5. 每条结论的**可信度分级**（A 已验证 / B 社区交叉验证 / C 推导或扩展）与来源，确保实现者能区分"事实"与"设计"。

> 本文中的 KDraw（奎享雕刻，`com.kvenjoy.kdraw`）指 Android 端上位机。TSIG 与其无隶属关系；文中对其行为的描述来自公开资源、二进制样本与社区开源实现的互操作研究，详见 §1.4 与 [CREDIBILITY.md](CREDIBILITY.md)。

---

## 1. 范围、术语与可信度

### 1.1 范围

本文规范：

- 上位机（Host）与机器控制器（Controller / Firmware）之间的**应用层协议**；
- 物理/链路传输的**最小要求**（串口参数、TCP/WS 端口与帧边界）；
- 作业的**流控、确认、重传、暂停/恢复、断点续写**；
- 与 KDraw 既有行为兼容所需的**方言子集**；
- 供第三方实现的**一致性要求**与测试向量。

不在本文范围：固件内部的运动规划（加减速、步进脉冲生成）、云服务账号体系、字体版权交易。

### 1.2 术语

| 术语 | 含义 |
|---|---|
| Host | 运行 TSIG 的设备（手机/桌面/浏览器） |
| Controller | 运行固件的机器主板（GRBL/ESP32/Marlin 板/EBB 等） |
| Transport | 传输通道：Serial / TCP / WebSocket / UDP / Mock |
| Dialect | 固件方言：把 Machine Action 编译为具体命令并解析响应 |
| Machine Action | 方言无关动作：`Move`、`PenDown`、`PenUp`、`Dwell`、`Home`、`SetOrigin`、`Jog`、`QueryStatus`、`Raw` |
| Line Protocol | 以 `\n`/`\r\n` 分隔文本命令的协议（GRBL、Marlin、EBB） |
| Frame Protocol | 带魔数、长度、序号、CRC 的二进制帧（TSIG-OFF） |
| Character Counting | GRBL 1.1 的字符预算流控：发送端维护固件 RX 缓冲占用（默认 128 字节） |
| Job | 一次完整书写任务（可包含多页/多块） |
| Checkpoint | 流式发送中记录的行号/字节偏移，用于断点续写 |

### 1.3 规范性语言

“必须（MUST）”“不得（MUST NOT）”“应当（SHOULD）”“可以（MAY）”按 RFC 2119 解释。

### 1.4 可信度分级

| 级别 | 定义 | 示例 |
|---|---|---|
| **A · 已验证** | 规范原文、协议文档、样本二进制或本仓库 CI 反编译产物可直接验证 | GRBL `?` 状态报告、`ok`/`error:N`、Marlin `M115`、EBB `XM` 语法；gfont v6 头部 TEA 解密；APK 资源字符串 |
| **B · 社区交叉验证** | 至少两个独立开源实现或一个可复现实现 + 样本相符 | K_AT `G1G90 E0.2/6` 笔控；KDraw 的 `$30/$31/$6` 设置映射；ESP 主板"先上传后脱机书写"行为（来自 APK 文案与 CNCDraw/writing-machine 文档） |
| **C · 推导 / 扩展** | TSIG 为提高性能/健壮性新增，或基于有限证据推导；实现必须可关闭/降级 | TSIG-OFF 二进制帧、`HELLO` 能力协商、UDP 发现、断点续写检查点格式 |

**实现原则**：Host 在未知固件上必须优先按 A/B 级行为工作；C 级扩展必须先经能力协商，未协商时回退到逐行文本模式。

### 1.5 来源

1. GRBL 官方文档与 `grbl/grbl` 源码（v1.1）：`$$` 设置、实时命令、字符计数流控。 **[A]**
2. Marlin 固件文档：`M115`、`M280`、`M106/M107`、`Resend:`。 **[A]**
3. EiBotBoard（EBB）指令手册：`XM`、`SP`、`SC`、`QS`、`V`、`R`、`ES`。 **[A]**
4. `jiangmuran/CNCDraw`：`cncdraw/device/*`、`letter` 排版与固件命令构造。 **[B]**
5. `firefly55510/writing-machine`：`docs/protocols.md` 对 `com.kenjoy.kenjoycnc.machine.*` 的移植记录。 **[B]**
6. `yingyinbuzz/kvenjoy_utils`、`ZLF0621/kdraw-gfont-tools`、`ankunding2006/gfont-print-studio`：gfont 解密/格式。 **[B]**
7. 本仓库样本 `samples/kdraw-1.9.2.apk` 的资源字符串、Manifest、native 库；CI 反编译产物。 **[A]**

---

## 2. 参考模型

### 2.1 七层模型

```text
┌──────────────────────────────────────────────────────────────┐
│ L6 Application   创作台 / 字库工坊 / 工具箱 / 作业队列           │
├──────────────────────────────────────────────────────────────┤
│ L5 Job            JobPlan（分块、检查点、进度、暂停/恢复）        │
├──────────────────────────────────────────────────────────────┤
│ L4 Engine         Layout → Toolpath → G-code IR              │
├──────────────────────────────────────────────────────────────┤
│ L3 Dialect        FirmwareDialect（GRBL/Marlin/K_AT/EBB/Raw） │
├──────────────────────────────────────────────────────────────┤
│ L2 Framing        行文本编解码 / TSIG-OFF 帧编解码               │
├──────────────────────────────────────────────────────────────┤
│ L1 Transport      Serial / TCP / UDP / WebSocket / Mock       │
├──────────────────────────────────────────────────────────────┤
│ L0 Physical       USB CDC-ACM、UART、Wi-Fi、BLE、RS-485        │
└──────────────────────────────────────────────────────────────┘
```

**边界契约**：

- L4 及以下只依赖纯 Dart 库，不依赖 Flutter UI，可在无头环境单测。
- L3 不直接触碰 Transport；它只做 `Action → List<Command>` 与 `ResponseLine → List<DeviceEvent>` 的纯函数转换。
- L5 负责确认、窗口、重传、检查点；L3 不保存跨命令状态（除设置缓存外）。
- 所有层通过事件流上报：`Connected`、`Handshake`、`CommandSent`、`Response`、`Ack`、`Error`、`Resend`、`Status`、`Progress`、`JobFinished`、`Disconnected`。

### 2.2 状态机

```text
        ┌──────────┐  open()   ┌───────────┐  probe()  ┌────────────┐
        │Idle      │──────────▶│Connecting │──────────▶│Handshaking │
        └──────────┘           └───────────┘           └─────┬──────┘
             ▲                       │ fail                 │ detected
             │ close()               ▼                      ▼
        ┌────┴─────┐           ┌───────────┐          ┌───────────┐
        │Closing   │◀──────────│  Failed   │          │   Ready   │
        └──────────┘           └───────────┘          └─────┬─────┘
                                                           │ startJob
                                                  ┌────────▼────────┐
                                                  │     Running     │
                                                  └───┬────────┬────┘
                                            pause()   │        │ error/alarm
                                                ┌─────▼───┐  ┌─▼───────┐
                                                │ Paused  │  │  Error  │
                                                └─────┬───┘  └─────────┘
                                                      │ resume()
                                                      ▼
                                                  Running / Ready
```

**要求**：

- 连接失败或握手超时（默认 5 s）必须进入 `Failed` 并释放 Transport。
- `Error` 状态下不允许自动发送新命令；用户确认后可 `reset()` 回 `Ready`。
- 收到固件 `Alarm`/`error:` 时，未完成的 Job 必须停在检查点，不得静默丢弃。
- 主动断开时必须先停止发送线程，再关闭端口；串口默认不发送软复位（避免误清坐标），除非用户显式选择“断开并复位”。

### 2.3 能力协商（TSIG 扩展，C 级）

连接后 Host 通过握手识别方言，并建立 `Capabilities`：

```dart
class MachineCapabilities {
  final FirmwareFamily family;       // grbl | marlin | kat | ebb | raw
  final String? version;
  final bool characterCounting;      // GRBL >= 1.1
  final bool resendByLine;           // Marlin
  final bool ebbPacing;              // EBB
  final bool paperSensor;            // K_AT
  final bool offlineUpload;          // TSIG-OFF 支持
  final int rxBufferBytes;           // 默认 128
  final Set<PenKind> penKinds;
}
```

GRBL 在发送 `$$` 后若出现 `$` 设置行且版本号 ≥ 1.1，则 `characterCounting = true`；Marlin 在 `M115` 响应包含 `FIRMWARE_NAME` 时启用 `resendByLine`。其余字段由用户配置档补齐。

---

## 3. 传输层

### 3.1 串口（USB CDC-ACM / UART）

| 参数 | 值 | 说明 |
|---|---|---|
| 波特率 | 115200（默认）、230400、250000、921600 | 必须支持 115200；自动探测不应盲目遍历（会触发固件垃圾解析） |
| 数据位 / 校验 / 停止位 | 8 / N / 1 | 必须 |
| 流控 | 无（None） | 硬件流控仅在有 RTS/CTS 的板卡上启用 |
| 行结束 | GRBL/EBB：`\r\n`；Marlin/K_AT：`\n`；接收端兼容 `\r`、`\n`、`\r\n` | 发送端按方言选择 |
| 编码 | ASCII / UTF-8 | G-code 命令为 ASCII；注释可含 UTF-8，但发送前应剔除 |

**缓冲区与分片**：单次 `write` 建议 ≤ 256 字节；不得在命令中间拆分（除字符计数流控允许的按字符预算分批外，仍以完整行为单位入队）。

### 3.2 TCP（Wi-Fi 模块 / ESP 主板）

- 默认端口：**8080**（TSIG 约定，可配置）。KDraw 文案中的“地址/端口”“WIFI 名称”“网络地址/端口”表明其 Wi-Fi 连接由用户填写 Host+Port **[B]**。
- 连接建立后直接进入方言握手；TSIG-OFF 模式下先发送 `HELLO` 帧。
- 必须设置 TCP_NODELAY（若平台支持），避免小包被 Nagle 合并造成额外 RTT。
- 空闲保活：30 s 无数据发送 `?` 或 `TSIG PING`；连续 3 次无响应判定断线。

### 3.3 UDP（设备发现，TSIG 扩展）

- 目的端口：**47808**（TSIG discovery），广播地址 `255.255.255.255` 或子网广播。
- 探测包：`"TSIG-DISC/1"`；设备响应 JSON：`{"tsig":1,"name":"...","ip":"...","port":8080,"board":"esp32","mac":"...","fw":"..."}`。
- 只用于发现，不承载作业数据。发现结果由用户确认后转为 TCP 连接。

### 3.4 WebSocket

- 用于浏览器（Web 版）通过本地桥接器（`tsig-bridge`）或 Wi-Fi 模块的 WS 服务访问串口/机器。
- 二进制帧承载 TSIG-OFF；文本帧承载行协议。一条 WS 连接只允许一种模式，通过 `HELLO` 协商。
- 默认路径 `/ws`，端口 8081。

### 3.5 蓝牙

- 优先 BLE NUS（Nordic UART Service）或厂商透传服务；经典蓝牙 SPP 用于老主板。
- BLE MTU 协商后单包 ≤ MTU-3；TSIG-OFF 帧必须支持任意分片重组。
- 蓝牙链路 RTT 波动大，必须启用确认窗口与超时重发（见 §7）。

### 3.6 Mock 传输

- 用于测试与演示：内置 GRBL 1.1h / Marlin 2.0 / K_AT / EBB 仿真器。
- 必须支持：可配置行延迟、随机丢 ACK、注入 `error:N`、`Resend:N`、`Alarm`、`paper ready`，并校验 Host 的恢复行为。

---

## 4. 行协议规范（Line Protocol）

### 4.1 命令语法

- 命令为可打印 ASCII 文本，以行结束符终止。
- 一条命令可包含多个以空格分隔的 G-code 字词（word），如 `G1G90 X1.000 Y2.000 F1500`。**为兼容固件解析器，TSIG 默认输出空格分隔**：`G1 G90 X1.000 Y2.000 F1500`。对已确认只接受紧凑写法的方言（如 K_AT 的 `G1G90 E0.2 F4000`）按方言模板输出。
- 数值格式：坐标 3 位小数；进给速度为整数或 1 位小数；必须去除负零（`-0.000` → `0.000`）。
- 注释 `( ... )` 与 `; ...` 只在 Raw 模式允许发送；常规作业必须剔除。
- 所有命令必须以大写字母发送。

### 4.2 响应语法

| 响应 | 解析 | 语义 |
|---|---|---|
| `ok` | Ack | 命令被接受（逐行模式）或一行完成（字符计数模式） |
| `error:N` | Error(code=N) | 命令被拒绝；N 为固件错误码 |
| `ALARM:N` / `Alarm` | Alarm | 固件进入报警状态，需解锁/复位 |
| `<...>` | Status | GRBL 实时状态报告：`<State|MPos:x,y,z|FS:..|...>` |
| `[MSG:...]` | Info | 信息行，不阻塞流 |
| `[GC:...]` / `[HLP:...]` | Info | GRBL 1.1 反馈 |
| `Resend: N` / `Resend:N` | Resend(n) | Marlin 请求从第 n 行重发 |
| `Start` | Info | Marlin 开始 SD 打印 |
| `echo:...` / `FIRMWARE_NAME:...` | Info | Marlin 握手/设置 |
| `EBB ... Version ...` | Info | EBB 固件标识 |
| `OK`（大写） | Ack | EBB 命令接受（与 GRBL `ok` 等价，解析时大小写不敏感） |
| `paper ready` / `paper empty` | Sensor | K_AT 纸张状态 |
| `Error:...` | Error | K_AT / Marlin 文本错误 |

**规则**：

- 解析器必须容错：忽略空行、前后空白、非 UTF-8 字节（以 Latin-1 替换）。
- 未知行必须作为 `Raw` 事件上报，不得当作 `ok`。
- 一行可能同时产生多个事件（例如 `[MSG:...]` 后跟 `ok`），必须按顺序派发。

### 4.3 实时命令（GRBL）

实时命令为单字节，可在任意时刻插入发送流，不需要等待 `ok`：

| 字节 | 功能 |
|---|---|
| `?`（0x3F） | 查询状态，返回 `<...>` |
| `!`（0x21） | 进给保持（Feed Hold） |
| `~`（0x7E） | 循环启动（Cycle Start / 恢复） |
| `0x18`（Ctrl-X） | 软复位（Grbl 重置） |
| `0x84` | 安全门（若有） |
| `0x90`–`0x9F` | 进给倍率/快速倍率覆盖（按 GRBL 文档位分配） |

TSIG 要求：暂停使用 `!`（优先）或停止入队 + 等待队列排空；**不得用 `0x18` 实现暂停**（会丢失坐标系与设置）。

### 4.4 握手与识别顺序

Host 连接后按以下顺序探测（每步超时 2 s，总超时 5 s）：

1. 读取 500 ms 内的横幅（GRBL 启动横幅 `Grbl 1.1h ['$' for help]`）。
2. 若包含 `Grbl` → 判定 `grbl`，解析版本；发送 `$$` 读取设置（可选）。
3. 否则发送 `M115\r\n`（换行符按 Marlin 预设 `\n`；先试 `\n`，无响应 500 ms 后重试 `\r\n`）；响应含 `FIRMWARE_NAME` → `marlin`；若同时含 `K_AT` → `kat`。
4. 否则发送 `V\r\n` 或 `R\r\n`；响应匹配 `EBB` → `ebb`。
5. 均失败 → `raw`（需要用户手动选择配置档）。

握手期间收到 `error:1`（GRBL 未知命令）不应视为失败；继续下一步。识别成功后必须清空接收缓冲中的残留行，避免把握手尾包当作业确认。

---

## 5. TSIG 动作模型与方言编译

### 5.1 中间动作（MachineAction）

```dart
sealed class MachineAction {}
class Move extends MachineAction { final double x, y; final double? z; final double feed; final bool rapid; }
class PenDown extends MachineAction {}
class PenUp extends MachineAction {}
class Dwell extends MachineAction { final double seconds; }
class Home extends MachineAction { final bool x, y, z; }
class SetOrigin extends MachineAction {}
class Jog extends MachineAction { final double dx, dy, dz; final double feed; }
class QueryStatus extends MachineAction {}
class RawCommand extends MachineAction { final String text; }
```

- `Move.rapid == true` 编译为 `G0`，否则 `G1`。
- 坐标按机器配置档的 `offsetX/offsetY`、轴反转、XY 交换先做变换；**变换必须发生在 L4，方言不处理几何**。
- 笔控动作由方言根据 `PenConfig` 生成抬/落笔命令序列。

### 5.2 方言接口

```dart
abstract class FirmwareDialect {
  String get id;                       // "grbl" | "marlin" | "kat" | "ebb" | "raw"
  String get name;
  LineEnding get lineEnding;
  MachineCapabilities capabilitiesFromHandshake(HandshakeResult h);
  List<String> handshakeCommands();
  DeviceEvent? parseLine(String line);
  List<String> compile(MachineAction action, MachineProfile profile);
  List<String> applySettings(MachineProfile profile);
  List<String> jobStart(MachineProfile profile, JobMeta meta);
  List<String> jobEnd(MachineProfile profile);
  List<int> realtime(RealtimeCommand cmd);
  List<String> recover(Recovery recovery, MachineProfile profile);
}
```

**契约**：

- `compile()` 必须是纯函数；相同的 `(action, profile)` 必须产生相同命令序列。
- 方言不得读取系统时间、不得发网络请求、不得持有 Transport 引用。
- 对不支持的动作，必须抛出 `UnsupportedAction`，由上层降级（例如 EBB 不支持 `Dwell` 时拆成 `G4` 或在 Host 侧延时）。

### 5.3 笔控配置

```text
PenConfig {
  kind: Servo | ServoBachin | Laser | Stepper | EStepper | Fan | Ebb
  downValue, upValue          // 舵机位置 / 激光功率 / Z 高度
  zSpeed                       // 步进笔控速度
  dwellDownMs, dwellUpMs       // 落笔/抬笔后停留
}
```

**延时单位陷阱（必须处理）**：GRBL `G4 P` 以**秒**为单位；Marlin `G4 P` 以**毫秒**为单位。TSIG 的 `Dwell` 始终以秒表示，由方言转换：GRBL 输出 `G4 P0.200`，Marlin 输出 `G4 P200`。

---

## 6. 方言规范

### 6.1 GRBL（一等公民）

**A 级事实**（GRBL 官方文档）：

- 行协议：`ok`、`error:N`、`ALARM:N`、`<...>` 状态报告、`[MSG:...]`。
- 设置：`$$` 输出 `$N=value (comment)`；`$N=value` 写入；`$#` 查看坐标；`$G` 查看解析器状态；`$X` 解锁 Alarm。
- 实时命令：见 §4.3；`?` 状态格式 `<Idle|MPos:0.000,0.000,0.000|FS:0,0>`，MPos 为机械坐标、WPos 为工作坐标。
- 点动：`$J=G21G91 X..Y..F..`（v1.1）；旧版本用 `G21G91 G0/G1`。
- 字符计数：固件 RX 缓冲 128 字节，其中 1 字节保留，发送端可用 127 字节；每发送一行从预算扣除 `len(line)+1`（换行符），每收到 `ok`/`error` 归还该行预算。

**TSIG 约定（B/C 级）**：

- 作业开始序列：`G21`（毫米）→ `G90`（绝对坐标）→ `F{drawFeed}` → 抬笔 → `G92 X0 Y0`（可选，若配置“自动设原点”）→ `customStart`。
- 作业结束序列：抬笔 → 延时 → 回原点策略（配置：不回 / 回 X0Y0 / 回安全位）→ `customEnd`。
- 运动命令：`G0 X.. Y.. F{jogFeed}` / `G1 X.. Y.. F{drawFeed}`；Z 轴仅笔控步进时输出。
- 笔控（`PenConfig.kind`）：

| kind | PenUp | PenDown | 备注 |
|---|---|---|---|
| Servo | `M5` + `G4 P{off}` | `M3 S{down}` + `G4 P{on}` | KDraw 中 `laser_power` 复用为舵机 S 值 **[B]** |
| Laser | `M5` | `M3 S{power}` | 激光模式；GRBL `$32=1` 时应启用 |
| Stepper | `G1 G90 Z{zOff} F{zSpeed}` | `G1 G90 Z{zOn} F{zSpeed}` | `zOff < zOn` |
| ServoBachin | `M3 S{upValue}` | `M3 S{downValue}` | 通过 `$83` 或用户选择判定 **[B]** |

- 设置同步：若可用且非 Stepper，写 `$30={upValue}`、`$31={downValue}`、`$6={0|1}`（按固件约定 inverse mask）；失败不阻塞作业，只上报 Warning。 **[B]**
- 状态轮询：默认 500 ms 一次 `?`；作业中可降到 250 ms；空闲时 1000 ms。暂停/恢复时立即查询一次。
- Alarm 处理：收到 `ALARM:N` → 状态机进入 `Error`，停止发送；用户确认后发送 `$X` 解锁，并重新抬笔、回零或从检查点恢复。

**GRBL 错误码摘要**（完整表见 GRBL 文档，Host 必须内置中文解释）：

| 码 | 含义 |
|---|---|
| 1 | G 代码字词格式错误 |
| 2 | 缺少数字/负号 |
| 3 | `$` 系统命令无效（旧版） |
| 20 | 不支持的 G 代码 |
| 21 | 同一行出现多个模态 G 代码 |
| 22 | 未设置进给率（G1 无 F） |
| 23 | 未设置坐标系（G92/G54 缺失） |
| 24 | 同一行多个 M 代码 |
| 25 | 重复的字词 |
| 26 | 行号错误 |
| 27 | 未设置进给率 |

### 6.2 Marlin

**A 级事实**：

- 握手：`M115`，响应含 `FIRMWARE_NAME:Marlin ...`。
- 逐行 `ok`；错误/重发：`Resend: N`（从第 N 行重发）；`Error:...`。
- 笔控：`M280 P0 S{value}`（舵机）；`G1 Z` 或 `G1 E`（步进）；`M106/M107`（风扇）。

**TSIG 约定（B 级）**：

- 行结束符 `\n`。
- 作业开始：`G21` → `G90` → `G0 X0 Y0 F{jogFeed}` → 抬笔；结束：抬笔 → 空程回原点（可配置）→ 延时（`G4 P{ms}`）。
- 笔控表：

| kind | PenUp | PenDown |
|---|---|---|
| Servo | `M280 P0 S{up}` | `M280 P0 S{down}` |
| Stepper | `G1 G90 Z{upMm} F{zSpeed}` | `G1 G90 Z{downMm} F{zSpeed}` |
| EStepper | `G1 G90 E{upMm} F{zSpeed}` | `G1 G90 E{downMm} F{zSpeed}` |
| Fan | `M107` | `M106 S{fanSpeed}` |

- `Resend: N` 处理：Host 必须保留最近 N 行（或全部）的发送队列；收到后把发送游标回退到 N 并重发，直到收到 `ok`；若连续 3 次重发同一行，停止并报错。
- 不主动轮询状态（Marlin 无统一状态行）；通过 `M105` 可选获取温度等，TSIG 不将其用于作业状态。

### 6.3 K_AT（奎享自动换纸主板）

**B 级事实**（来自社区移植记录与 APK 文案“选择动作（提示：非ESP主板机器请勿后台运行本程序…）”“纸 ready”类提示）：

- 复用 Marlin 行协议与 `M115` 握手，响应含 `K_AT`。
- 笔控固定：抬 `G1G90 E0.2 F4000`；落 `G1G90 E6 F4000`。
- 传感器/状态：`paper ready`；`Error:` 表示缺纸/传感器异常。
- 换纸动作（可选）：`G0 Y420 F8000`、`G0 X290 F3000`（按机型尺寸，TSIG 将其放入机器配置档而非硬编码）。
- 支持离线脱机书写（ESP 主板 + SD 卡 / 片内 Flash）：Host 先上传代码，再启动主板自行书写；此时 Host 可断开。**[B]**

**TSIG 约定**：

- 检测到 `K_AT` 时强制 `paperSensor = true`，并在作业中监听 `paper ready`。
- 上传/脱机流程优先使用 TSIG-OFF（§8）；若主板仅支持文本上传，则使用 `jobStart` 定义的 `UPLOAD` 方言子集（见 §8.7）。
- K_AT 的进给率、坐标单位按毫米与分钟（Marlin 语义）；笔控 E 轴值单位由机器配置档给出。

### 6.4 EBB / AxiDraw（EiBotBoard）

**A 级事实**：

- 命令：`XM,{duration_ms},{dx_steps},{dy_steps}` 相对移动；`SP,{0|1},{delay_ms}` 抬落笔；`SC,{param},{value}` 设置；`QS` 查询；`V` / `VV` 查询版本；`R` 复位；`ES` 急停（按固件版本）。
- 应答 `OK`；`XM` 应答包含固件接受的运动时长，用于节流。

**TSIG 约定（B/C 级）**：

- 坐标换算：`steps = round(mm * mmToSteps)`，使用**小数步累加器**避免累计误差；速度 `v = feed/60 * mmToSteps` 步/秒，上限 `maxStepRate`（默认 25000）；`dur = max(1, round(max(|dx|,|dy|) / v * 1000))`。
- 笔控：落 `SP,0,{dwellDownMs}`，抬 `SP,1,{dwellUpMs}`。
- 流控：EBB 的 `OK` 只表示命令被接收；Host 必须按 `XM` 应答中的 duration 维护**运动队列水位**（默认队列深度 2，本地时钟节流），而不是逐行等待。
- 作业结束：抬笔 → 空程回原点（累计坐标取反）→ 完成。
- 不支持字符计数；`capabilities.ebbPacing = true`。

### 6.5 Raw 方言

- 用户自定义开始/结束命令、笔控命令模板与行结束符。
- 支持变量占位符：`{x}`、`{y}`、`{z}`、`{f}`、`{power}`、`{up}`、`{down}`。
- 流控可配置为：逐行等待 `ok`（若固件有）/ 固定延时（默认 20 ms/行）/ 不等待（仅调试）。

---

## 7. 流式发送与性能

### 7.1 三种模式

| 模式 | 适用 | 确认方式 | 吞吐特征 |
|---|---|---|---|
| **Line-Ack** | Marlin、K_AT、旧 GRBL | 每行等 `ok` | 受 RTT 限制：`1 / RTT` 行/秒 |
| **Character-Counting** | GRBL ≥ 1.1 | 每个 `ok` 归还字符预算 | 受串口带宽与规划器限制 |
| **EBB-Pacing** | EBB | `XM` 返回时长 + 队列水位 | 受运动时长限制 |

### 7.2 GRBL 字符计数算法

```text
budget = 127                      # RX 缓冲 128 字节 - 1 保留
inFlight = deque<Line>()

on_start:
  while !done && budget >= nextLine.len + 1:
      send(nextLine)
      budget -= nextLine.len + 1
      inFlight.push(nextLine)     # 记录行号与字节数

on_ack(lineBytes):
      budget += lineBytes
      checkpoint.advance()        # 仅当确认到该行才推进
      pump()

on_error(n):
      halt(); report(n)           # 不自动重发，让用户/上层决定
```

**关键细节**：

- 每行预算 = `len(line) + 1`（换行符也占 RX 缓冲）。
- 空行不发送；注释不发送。
- `ok` 对应 FIFO 队首行，而不是"当前最后一行"；Host 必须按队列顺序归还预算。
- 收到 `error`/`Alarm` 时，队列中所有未确认行的预算处理：清空 `inFlight`，标记检查点为最后确认行；重新连接后从检查点续写。
- 预算计算不得使用估算值代替真实字节数；UTF-8 非 ASCII 字符按字节计。
- 可选优化：将多条短命令合并为一行（例如 `G1 X.. Y..` 与 `G1 X.. Y..` 不能合并，因为每条移动是独立的；但 `G21` + `G90` 可合并为 `G21 G90`）。合并后按合并行计预算。

### 7.3 自适应窗口（TSIG 扩展，C 级）

对于 TCP/WebSocket/蓝牙等有抖动链路，字符计数之外再维护**未确认行数窗口** `W`：

- 初始 `W = 8`；每收到 8 个连续 `ok`，`W = min(W*2, 64)`；发生超时或重发，`W = max(W/2, 1)`。
- 窗口仅限制"已发送未确认行数"，不替代字符预算；两者取更严格者。
- 记录 RTT（发送时间戳 → `ok` 到达时间）的中位数与 P95，并在遥测中显示。
- 若 P95 > 300 ms 且窗口 > 16，可降低状态轮询频率，避免带宽被 `?` 占用。

### 7.4 断点续写

- Job 被编译为 `List<CommandLine>`，每行带 `index`（从 0 开始）。
- 每收到一次 `ok`，将 `ackedIndex` 写入检查点（内存 + 可选本地持久化）。
- 断线/暂停/错误后恢复：
  1. 重新握手、重新应用设置（`applySettings`）；
  2. 重新抬笔、回原点策略按配置执行；
  3. 从 `ackedIndex + 1` 继续发送；若固件状态丢失（例如 GRBL 复位），先重放 `G90`/`G21` 与最后已知坐标的 `G92`（可选），或从安全的"块起点"重发（每 500 行一个关键帧）。
- **关键帧**：每 N 行（默认 500）记录 `{lineIndex, x, y, penDown}`；恢复时从最近关键帧开始重发，避免依赖固件的坐标记忆。关键帧间隔可按作业体积配置。

### 7.5 性能指标与理论

串口 115200 8N1 的理论有效载荷约 11,520 字节/秒。典型书写行 `G1 X123.456 Y78.901 F1500\r\n` 约 30 字节 → 理论上限约 380 行/秒。

- Line-Ack 模式：若 RTT = 2 ms，理论上限约 500 行/秒（串口成为瓶颈）；若经蓝牙/Wi-Fi 桥 RTT = 20 ms，上限约 50 行/秒。
- 字符计数模式：127 字节预算约可容纳 4 行 30 字节命令，RTT 20 ms 时可达 `4/0.02 = 200` 行/秒（提升约 4 倍）；RTT 5 ms 时接近串口上限。
- 作业体积：1,000 个汉字、每字 30 个折点 → 约 30,000 条移动 + 1,000 次抬落笔 ≈ 35,000 行 ≈ 1.1 MB 文本；115200 波特下纯传输 ≈ 95 秒。TSIG-OFF 二进制帧将坐标压缩为 int32/float32 并用块 CRC 校验，可再降低 20%–35% 的传输字节（C 级，§8）。

**必须采集的遥测**：发送行/秒、字节/秒、ACK RTT P50/P95、窗口大小、预算占用、重发次数、暂停次数、作业预计剩余时间。

### 7.6 作业块与优先级

- 大作业必须分块（默认 2,000 行/块），块间插入一次状态查询（`?`）以确认固件未进入 Alarm。
- 实时命令（暂停/恢复/状态）走独立高优先级通道，不得排在作业队列之后。
- 取消作业：立即停止入队 → 发送暂停（`!` / `M0` 不适用）→ 等待队列排空或超时 → 抬笔 → 按配置决定是否复位。GRBL 不得用 `0x18` 作为常规取消手段；仅用户选择“强制取消”时发送。


---

## 8. TSIG-OFF 二进制帧协议（可选扩展）

> **可信度：C 级（TSIG 设计）**。TSIG-OFF 是对"离线主板 / 高延迟链路 / 断点续写"的增强，不是 KDraw 已公开协议的复刻。未协商时，Host 必须使用 §4–§7 的文本行模式。所有整数字段默认**大端序**（与 gfont 一致）；实现可在 `HELLO` 中协商小端（`endian` 字段），但默认且必须支持大端。

### 8.1 帧格式

```text
 0                   1                   2                   3
 0 1 2 3 4 5 6 7 8 9 0 1 2 3 4 5 6 7 8 9 0 1 2 3 4 5 6 7 8 9 0 1
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|      Magic "TS" (0x54 0x53)   |  Version (0x01)|   Type        |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|              Flags            |             Seq               |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|                         Payload Length                         |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|                          CRC32 (payload)                       |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|                        Payload (N bytes, 0..N)                 |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
```

- 头部固定 **16 字节**。`Payload Length` ≤ 4096（默认 MTU 1,500 时 ≤ 1,400 更佳）；超长作业必须分片。
- `CRC32`：标准 IEEE 802.3（多项式 `0xEDB88320`），覆盖 `Type`、`Flags`、`Seq`、`Payload Length` 与 `Payload` 全部字节（不含 Magic/Version/CRC 自身）。**接收端 CRC 错误必须丢弃该帧并回 `NACK`（若支持），不得执行部分载荷。**
- `Seq`：每方向独立，从 0 开始，每发送一帧 +1，模 65536。`HELLO` 的 Seq=0。
- `Flags`：bit0 `ACK_REQ`（要求对端回显 `ACK`）、bit1 `MORE`（分片未结束）、bit2 `NACK`（否定确认）、其余保留必须为 0。
- 字节序：默认大端。帧头中 `Seq`、`Payload Length` 在 `endian=1` 时改为小端（仅 `HELLO` 协商使用，v1 默认不启用，接收端可以忽略该字段）。

### 8.2 帧类型

| Type | 名称 | 方向 | 说明 |
|---|---|---|---|
| `0x01` | `HELLO` | Host↔Device | 能力协商；携带协议版本、可用类型、最大帧长、固件信息 |
| `0x02` | `HELLO_ACK` | Device→Host | 接受/拒绝；返回设备能力 |
| `0x03` | `PING` | Host→Device | 心跳（任意时刻）；设备立即回 `PONG` |
| `0x04` | `PONG` | Device→Host | 回显 `PING` 的 8 字节 token |
| `0x05` | `STATUS_REQ` | Host→Device | 查询设备/作业状态 |
| `0x06` | `STATUS` | Device→Host | 状态快照（JSON 或固定二进制，见 §8.4） |
| `0x07` | `JOB_BEGIN` | Host→Device | 声明作业：id、总字节、CRC、行数、元信息、块大小 |
| `0x08` | `JOB_CHUNK` | Host→Device | 作业数据块：块序号、偏移、CRC、压缩标志、数据 |
| `0x09` | `JOB_END` | Host→Device | 提交作业；设备校验总 CRC |
| `0x0A` | `JOB_START` | Host→Device | 启动作业（可带 `fromCheckpoint`） |
| `0x0B` | `JOB_PAUSE` | Host→Device | 暂停 |
| `0x0C` | `JOB_RESUME` | Host→Device | 恢复 |
| `0x0D` | `JOB_ABORT` | Host→Device | 中止 |
| `0x0E` | `ACK` | 双向 | 确认：对端 Seq、状态码（0=OK，非 0 见 §8.5） |
| `0x0F` | `NACK` | 双向 | 否定确认：对端 Seq、错误码、可选重试建议 |
| `0x10` | `JOB_PROGRESS` | Device→Host | 进度：已执行行/字节、状态、固件状态 |
| `0x11` | `JOB_DONE` | Device→Host | 完成：成功/失败/中止、耗时、检查点 |
| `0x12` | `LIST_REQ` / `LIST_RESP` | Host↔Device | 列出设备上的作业 |
| `0x13` | `DELETE` | Host→Device | 删除设备上的作业 |
| `0x14` | `RAW_LINE` | 双向 | 承载一行文本命令/响应（兼容桥接） |
| `0x15` | `NOTICE` | Device→Host | 异步通知（缺纸、限位、固件告警） |

**向前兼容规则**：收到未知 `Type` 必须回 `NACK`（错误码 `UNSUPPORTED_TYPE`）并继续处理后续帧；不得断开连接。

### 8.3 HELLO 载荷（JSON，UTF-8）

为便于调试与跨语言实现，v1 的 `HELLO` 载荷为 JSON 对象（长度必须落在帧 Payload 内）：

```json
{
  "proto": "TSIG-OFF/1",
  "impl": "tsig-flutter",
  "implVersion": "0.1.0",
  "maxFrame": 1400,
  "types": [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21],
  "firmware": {"family": "grbl", "version": "1.1h"},
  "offline": {"storageBytes": 4194304, "freeBytes": 2097152, "supportsCompression": true},
  "features": {"crc32": true, "zlib": true, "push": true},
  "nonce": "base64-16B"
}
```

- `HELLO_ACK` 字段：`accepted: bool`、`reason`（拒绝时）、`maxFrame`、`types`、`firmware`、`offline`、`nonce`（回显）。
- 若对端返回 `accepted=false`，Host 必须回退文本行模式（若连接是串口/TCP 且固件支持）或断开并提示。
- `nonce` 在无认证场景只是回显；有共享密钥时用于 §11.2 的挑战响应。

### 8.4 二进制块与状态

`JOB_CHUNK` 载荷：

```text
u16 chunkIndex
u32 offset
u32 uncompressedLength
u32 length
u8  compression (0=none, 1=zlib)
u32 crc32Uncompressed
bytes data[length]
```

`STATUS` 载荷（v1 实际布局 32 字节；文档早期写作 40 字节，接收端读取前 32 字节并忽略可选 8 字节尾部保留区）：

```text
u8  state       (0=idle,1=homing,2=ready,3=running,4=paused,5=error,6=alarm,7=uploading)
u8  flags       (bit0=paperReady, bit1=paperError, bit2=limitX, bit3=limitY, bit4=limitZ, bit5=busy)
i32 posX_um     (微米；或按 firmware 单位)
i32 posY_um
i32 posZ_um
u16 progress_permille (0..1000)
u16 queueDepth
u16 lastError
u32 jobId
u32 fwStatus
u32 crc
```

**编码约定**：坐标以**微米**为单位的 int32（±2147 m 范围），gfont 坐标在 Host 侧除以 1000 转为毫米；若固件仅支持浮点，使用 `firmware.family` 判断单位。进度以千分比表示，避免 16 位溢出。

### 8.5 确认与重传

- 每个 `JOB_CHUNK` 必须设置 `ACK_REQ`；设备逐块回 `ACK`（或 `NACK`）。
- 窗口：默认一次最多 4 个未确认块（可协商，`HELLO` 可带 `window`）；每块 ≤ 1024 字节。
- 超时：串口 500 ms，TCP/WS 1000 ms，BLE 1500 ms；指数退避 2 次后重连/中止，最多重试 5 次。
- `NACK` 错误码：

| 码 | 含义 | Host 行为 |
|---|---|---|
| 0x01 | CRC 错误 | 重发该块 |
| 0x02 | 序号错误 | 回退到期望块号重发 |
| 0x03 | 空间不足 | 提示清理后重试 |
| 0x04 | 不支持的压缩 | 用 `compression=0` 重发 |
| 0x05 | 不支持的类型 | 停止使用该类型 |
| 0x06 | 校验和不匹配 | `JOB_BEGIN` 后全量重传 |
| 0x07 | 忙 | 等 500 ms 重试 |
| 0x08 | 未认证 | 走认证流程或断开 |

### 8.6 作业生命周期（离线主板）

```text
Host                                Device (ESP mainboard)
 │  HELLO ─────────────────────────────▶ │
 │  ◀────────────────────────── HELLO_ACK│
 │  JOB_BEGIN {id, bytes, crc, lines} ─▶ │
 │  ◀────────────────────────────── ACK  │
 │  JOB_CHUNK #0 (ACK_REQ) ────────────▶ │
 │  ◀────────────────────────────── ACK  │
 │  ...                                  │
 │  JOB_END ───────────────────────────▶ │
 │  ◀────────────────────── ACK (总校验) │
 │  JOB_START ─────────────────────────▶ │
 │  ◀──────────────── ACK + JOB_PROGRESS │
 │  (可选断开；设备脱机书写)               │
 │  ┄┄ 重新连接 ┄┄                       │
 │  STATUS_REQ ────────────────────────▶ │
 │  ◀──── STATUS (state=running/done)    │
 │  LIST_REQ ──────────────────────────▶ │
 │  ◀──────────────────── LIST_RESP      │
```

- `JOB_BEGIN` 里的 `totalCrc` 为**原始未压缩作业字节**的 CRC32；设备必须逐块校验并在 `JOB_END` 后比对总 CRC。
- 设备应在 `JOB_START` 后立刻回 `ACK`，随后以 ≤ 1 Hz 频率推送 `JOB_PROGRESS`；Host 可随时 `STATUS_REQ`。
- 若设备支持断电续写，`STATUS` 的 `jobId` 与进度必须持久化；Host 重连后从 `JOB_RESUME` 继续或提示重新上传。
- 当设备不支持离线存储时，必须返回 `HELLO_ACK.accepted=false` 或 `NACK(0x03/0x05)`，Host 回退到实时流式发送。

### 8.7 文本上传兼容方言（无 TSIG-OFF 时）

部分 KDraw ESP 主板仅接受文本行协议。TSIG 定义最小兼容子集（B/C 级，需按实机再核对）：

```text
UPLOAD_BEGIN <size> <crc32> <name>
<base64 或原始文本行，逐行发送>
UPLOAD_END
RUN <jobId>
```

- 该子集**不是**已公开标准；Host 必须把命令前缀放在机器配置档里可编辑，默认关闭自动探测。
- 若主板不识别，回退到 §7 实时流式发送。
- 可信度：C。设计目的是让社区可以按实机抓包结果填写命令前缀，而无需改代码。

---

## 9. KDraw 兼容性与映射

### 9.1 已从样本与社区资料确认的事实

来自 `samples/kdraw-1.9.2.apk`（Manifest、资源字符串、native 库）与社区实现：

| 项 | 证据 | 级别 |
|---|---|---|
| 包名 `com.kvenjoy.kdraw`，版本 1.9.2（versionCode 52），minSdk 21 / target 34 | APK Manifest | A |
| 应用使用 360 加固（`com.stub.StubApp`、`libjiagu*.so`、`assets/.jgapp`），核心 DEX 加密/运行时装载 | APK 文件结构 + CI 反编译 | A |
| 支持连接方式：数据线（串口）、蓝牙、Wi-Fi（地址 + 端口）；“默认 Esp 主板”可脱机书写 | 资源字符串 `请用数据线连接写字机和手机`、`WIFI名称`、`网络地址`、`端口`、`蓝牙`、`默认Esp主板` 等 | A |
| 支持笔控类型：抬笔代码、落笔代码、抬/落笔位置、抬笔/落笔后暂停、书写速度、抬笔移动速度、方向控制距离 | 资源字符串 | A |
| 机器配置：新增机器、选择主板（ESP/通用）、坐标系、翻转 X/Y、交换 XY、自动设置原点、回原点、写完不自动回起点 | 资源字符串 | A |
| 固件方言包括 GRBL、Marlin、K_AT、EBB（通过社区移植代码与资源文案交叉） | CNCDraw / writing-machine / 资源字符串 `K_AT` 相关提示 | B |
| gfont v5/v6 字库：TEA-CBC 头 + ZIP 字形（本样本 5 个字库均为 v5/v6，已成功解析元数据与字形） | 本地解析验证（见 `docs/whitepaper/gfont-format.md`） | A |
| 云端服务存在（登录、云储存、上传字体/分享），但非离线书写必需 | 资源字符串与 CNCDraw service 文档 | B |

### 9.2 设置项映射

| KDraw 文案/配置 | TSIG MachineProfile 字段 | 说明 |
|---|---|---|
| 书写速度（毫米每分钟） | `drawFeed` | G1 进给 |
| 抬笔移动速度（毫米每分钟） | `jogFeed` | G0 进给 |
| 笔上下速度 | `zSpeed` | 步进笔控 |
| 抬笔/落笔位置 | `penUpValue` / `penDownValue` | 舵机 S 值或 Z 高度 |
| 抬笔代码 / 落笔代码 | `penUpTemplate` / `penDownTemplate` | Raw 方言/自定义 |
| 抬笔/落笔后暂停时间（秒） | `dwellUpMs` / `dwellDownMs` | 内部统一毫秒，编译时按方言换算 |
| 方向控制距离（毫米） | `jogStepMm` | 默认 10 mm |
| 自动设置原点 / 回原点 / 写完不自动回起点 | `autoZero` / `endHoming` | 编译进开始/结束序列 |
| 翻转 X / 翻转 Y / 交换 XY | `invertX` / `invertY` / `swapXY` | L4 几何变换（不在方言） |
| 机器名称、类型、端口、地址 | `MachineProfile` | 持久化为 JSON |

### 9.3 与 KDraw 的互操作边界

- TSIG **不修改** KDraw 安装或已有字体；仅读取 `.gfont` 文件。
- TSIG 生成的 G-code 使用标准 GRBL/Marlin/EBB 语法，可直接被 KDraw 兼容固件执行；G-code 的具体“落笔 Z 高度/舵机角度”依机器配置而定，不保证与 KDraw 默认值一致。
- 对“ESP 主板脱机上传”，TSIG 优先使用 TSIG-OFF；若主板只支持 KDraw 私有上传格式，用户可在配置档中填写命令前缀（§8.7），或使用实时流式发送。

---

## 10. 一致性与测试

### 10.1 必须通过的协议测试

| 编号 | 测试 | 期望 |
|---|---|---|
| T-01 | 发送 `?`，Mock 回 `<Idle\|MPos:0.000,0.000,0.000>` | 解析为 `Status(state=Idle, x=0, y=0, z=0)` |
| T-02 | 发送 `G1 X1 Y2 F1000`，Mock 回 `ok` | 状态变为 Ready；检查点前进 1 行 |
| T-03 | Mock 回 `error:20` | 状态 Error；作业停止；检查点保持 |
| T-04 | 字符计数：预算 127，发送 4 行 30 字节 | 第 4 行不得发送，直到收到第一个 `ok` |
| T-05 | `ok` 到达归属队首行，而非最后发送行 | 检查点按 FIFO 推进 |
| T-06 | Marlin 回 `Resend: 12` | 从第 12 行重发，最多 3 次后报错 |
| T-07 | ALARM 后发送 `$X`（GRBL） | 状态回 Ready，等待用户操作 |
| T-08 | 断开后重连 | 从最近检查点续写，已发送但未确认的行重发 |
| T-09 | TSIG-OFF 帧 CRC 错 | 回 NACK(0x01)，不执行，重发后继续 |
| T-10 | 未知帧类型 | 回 NACK(0x05)，连接保持 |
| T-11 | 大作业 5000 行，随机延时 | 无丢行、无重复执行；进度单调递增 |
| T-12 | 暂停 / 恢复 | 队列水位不溢出，恢复后不重复已确认行 |
| T-13 | 空行/注释/UTF-8 原始行 | 不入发送队列，预算不受影响 |
| T-14 | EBB `XM` 应答时长 | 按队列水位节流，不突发超过配置深度 |
| T-15 | K_AT `paper ready` / `Error:` | 触发传感器事件，缺纸暂停 |

### 10.2 参考实现边界

`app/lib/core/protocol/` 中：

- `dialects/grbl.dart`、`marlin.dart`、`kat.dart`、`ebb.dart`、`raw.dart` 实现 §6；
- `line_protocol.dart` 实现响应解析（§4.2）；
- `job_streamer.dart` 实现 §7 的字符计数、窗口、检查点、重传；
- `tsig_off.dart` 实现 §8 的帧编解码与上传状态机；
- `mock_device.dart` 提供 T-01–T-15 的仿真设备与错误注入。

所有实现必须脱离 Flutter UI 可运行：`flutter test`（或 `dart test`）不得依赖 Widget。

---

## 11. 安全与健壮性

### 11.1 默认安全假设

- 串口、USB、局域网 TCP/WS 默认视为**可信本地链路**；协议本身不包含强制认证（与 GRBL/Marlin/EBB 一致）。
- TSIG 不发送任何固件刷写指令；Raw 模式下的任意命令由用户显式输入，应用必须二次确认含 `$` 设置写入、`M` 类硬件动作的批量脚本。
- 所有来自设备的文本在控制台展示前必须转义控制字符；不得把设备响应拼接到 UI 的 HTML/脚本上下文。
- 作业文件与字体文件路径不得由外部输入直接拼接（防目录穿越）；文件选择只能来自系统文件选择器或应用沙箱。

### 11.2 可选认证（TSIG-OFF v1.1 预留）

- `HELLO` 可携带 `auth: {"alg":"hmac-sha256","nonce":"..."}`；设备返回挑战 `nonce`，Host 以共享密钥计算 `HMAC(nonce || "TSIG-OFF/1")` 放入后续 `JOB_BEGIN` 的 `authTag`。
- 无共享密钥时 `authTag` 为空；设备可配置为“仅允许无认证的本地子网连接”。
- 传输层可叠加 TLS（WebSocket `wss`）或 SSH 隧道；串口不提供机密性，敏感作业请勿使用不可信 USB 桥。

### 11.3 健壮性清单

- 所有解析器不得因畸形输入抛未捕获异常；必须返回 `ParseError` 并继续读下一行/帧。
- 帧长度超过 `maxFrame` 或声明长度与实际缓冲不符 → 丢弃并回 NACK；不得分配声明长度的内存。
- 行长度上限 1024 字节；超长行拆分为错误并丢弃。
- 所有超时定时器必须在断开时取消，避免重连后幽灵重发。
- 写队列设置上限（默认 4096 行 / 4 MB），超过即背压上层；不得无限增长导致 OOM。
- 日志滚动：内存保留最近 2000 条事件，完整日志写入沙箱文件（可关闭）。

---

## 12. 扩展注册与版本

- 协议版本：`TSIG/1.0`（文本行模式），`TSIG-OFF/1`（二进制帧）。
- 方言 ID：`grbl`、`marlin`、`kat`、`ebb`、`raw`；第三方方言以 `x-` 前缀（`x-custom`）注册。
- 帧类型 0x16–0x7F 保留给未来分配；0x80–0xFF 为厂商私有，必须在 `HELLO` 的 `types` 中声明。
- 向后兼容：新增帧类型不得改变既有字段布局；新增可选字段放在 JSON 载荷或固定载荷尾部（使用 `length` 判断是否存在）。
- 版本升级流程：在 `docs/whitepaper/` 增加修订记录，更新 `CHANGELOG.md` 的协议章节，补充测试向量。

---

## 13. 参考实现索引

| 文件 | 说明 |
|---|---|
| `app/lib/core/protocol/dialects/` | 方言实现（§6） |
| `app/lib/core/protocol/line_protocol.dart` | 行解析与事件（§4.2） |
| `app/lib/core/protocol/job_streamer.dart` | 字符计数/窗口/检查点（§7） |
| `app/lib/domain/protocol/tsig_off.dart` | TSIG-OFF 帧编解码（§8，已实现并单测） |
| `app/lib/core/transport/` | Serial/TCP/UDP/WebSocket/Mock（§3） |
| `app/lib/core/gfont/` | gfont 解析（§9、gfont 规范） |
| `tools/sim_device.py` | Python 参考仿真器（供外部实现做一致性测试） |
| `app/test/protocol_test.dart` | T-01–T-15 自动化测试 |

---

## 14. 修订记录

| 版本 | 日期 | 变更 |
|---|---|---|
| 1.0.0 | 2026-12-20 | 首版：七层模型、GRBL/Marlin/K_AT/EBB 方言、字符计数流控、TSIG-OFF 帧、测试矩阵 |

---

## 15. 参考文献

1. GRBL 1.1 文档与源码：https://github.com/gnea/grbl
2. Marlin Firmware 文档：https://marlinfw.org/docs/gcode/
3. EiBotBoard 指令集（AxiDraw）：https://evil-mad.github.io/EggBot/ebb.html
4. CNCDraw：https://github.com/jiangmuran/CNCDraw
5. writing-machine（Rust 重写与协议差异记录）：https://github.com/firefly55510/writing-machine
6. kdraw-gfont-tools（gfont 格式逆向）：https://github.com/ZLF0621/kdraw-gfont-tools
7. gfont-print-studio（gfont v5 与 WriteStudio 规范）：https://github.com/ankunding2006/gfont-print-studio
8. kvenjoy_utils（TEA 头解密与字形结构）：https://github.com/yingyinbuzz/kvenjoy_utils
9. TSIG 样本与反编译产物：`samples/kdraw-1.9.2.apk`、CI `decompile.yml` artifacts
10. TSIG gfont 格式规范：`docs/whitepaper/gfont-format.md`
