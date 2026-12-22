# 可信度与来源 · Credibility & Sources

TSIG 的白皮书、gfont 规范与实现都遵循同一条规则：**把"看到的""别人验证过的"和"我们自己设计的"分开写清楚**。本文件记录每条关键结论的来源、验证方式与局限。

## 1. 证据等级

| 等级 | 含义 | 要求 |
|---|---|---|
| **A · 已验证** | 规范文档/源码原文，或本仓库样本与 CI 产物直接验证 | 给出文件/行/偏移或命令输出；可复现 |
| **B · 社区交叉验证** | 至少两个独立开源实现一致，或一个实现与样本/资源字符串相符 | 列出两处来源；注明尚未实机验证部分 |
| **C · 推导 / 扩展** | TSIG 自身设计或有限证据推导 | 白皮书中明确标注，默认关闭或可回退 |

## 2. 主要来源

### 2.1 样本与 CI 产物（A）

- `samples/kdraw-1.9.2.apk`（41,312,241 bytes）
  - 包名 `com.kvenjoy.kdraw`，versionName 1.9.2，versionCode 52，compileSdk 34，minSdk 21。
  - `AndroidManifest.xml` 解码见 `docs/kdraw-manifest.xml`（TSIG 自研 AXML 解析器）。
  - 360 加固：`com.stub.StubApp`、`assets/libjiagu*.so`、`assets/.jgapp`；`classes.dex` 仅含 4 个类定义（shell），真实 DEX 加密/运行时装载。
  - 字体样本：5 个 `.gfont`（v5/v6），已用独立解析器成功读取元数据与字形数（见 `docs/whitepaper/gfont-format.md` §2.3）。
  - 资源字符串：`docs/kdraw-zh-strings.txt`（从 `resources.arsc` 全局字符串池提取，569 条含 CJK 字符串），用于确认连接方式、工具箱文案与机器配置项。
- `.github/workflows/decompile.yml` 运行时生成的 `analysis/`（apktool、jadx、dexdump）作为 artifact 发布。

### 2.2 固件协议（A/B）

| 协议 | 来源 | 等级 |
|---|---|---|
| GRBL 1.1 行协议、`$` 设置、`?` 状态、实时命令、字符计数 127 字节预算 | GRBL 官方文档与 `gnea/grbl` 源码 | A |
| Marlin `M115`、`M280`、`M106/M107`、`Resend:`、`G4` 毫秒 | Marlin 官方 G-code 文档 | A |
| EBB `XM/SP/SC/QS/V/R/ES`、`XM` 应答时长 | EiBotBoard 指令手册 | A |
| GRBL 笔控类型映射（Servo/Laser/Stepper/Servo_bachin）、Marlin 笔控映射、K_AT `G1G90 E0.2/E6`、EBB 步数换算与小数步累加 | `jiangmuran/CNCDraw`（`device/firmware.py`、`device/machine.py`）、`firefly55510/writing-machine`（`docs/protocols.md`） | B |
| KDraw ESP 主板"先上传后脱机书写"、`paper ready`、`Error:` 提示 | APK 资源字符串（`默认Esp主板`、`保守模式发送命令`、`脱机书写`）+ writing-machine 文档 | B |

### 2.3 gfont（A/B）

| 结论 | 来源 | 等级 |
|---|---|---|
| v5+ 头部 TEA-CBC、16 字节密钥、填充规则 | `yingyinbuzz/kvenjoy_utils`（`tea.py`/`cipher.py`/`gfont.py`）、`jiangmuran/CNCDraw`（`gfont/tea_cipher.py`）；两者独立，结果与 5 个样本一致 | A/B |
| 头部字段顺序与版本差异（v2 password、v4 unknown、v7 uuid） | `kvenjoy_utils/kvenjoy/gfont.py` + 样本解析 | A |
| 字形命令 0=MoveTo、1=LineTo、2=CubicBezier | `kvenjoy_utils/kvenjoy/graph.py`；0/1 在样本中广泛存在 | A |
| ZIP 条目名 = 十进制码点 | 样本 + 上述两个实现 | A |
| `enjoy` 明文容器（新版官方字库） | `ZLF0621/kdraw-gfont-tools/docs/gfont格式文档.md`（单一来源） | B |
| `gfont-print-studio` 的 88 字节元数据变体 | `ankunding2006/gfont-print-studio`（面向 WriteStudio 的自有格式） | B |
| priority 尾部 4 字节 | CNCDraw 文档有、kvenjoy_utils 写回无 | 争议，TSIG 做可选兼容 |

### 2.4 设计扩展（C）

- TSIG-OFF 帧协议、UDP 发现、`HELLO` 能力协商、断点续写关键帧、自适应窗口、遥测字段。
- `TSIG/1.0` 文本模式的开始/结束序列默认模板（可由 `MachineProfile.startGcode/endGcode` 覆盖）。
- 工具箱工具集合、UI/品牌、`.tsig` 工程格式。

## 3. 已识别的不确定性

1. **360 加固的真实 DEX 内容**：静态层面仅能确认外壳与加密载荷位置；核心 Java 类需依赖 CI 动态转储。若模拟器/反调试导致 dump 失败，CI 会保留日志并回退到资源/社区资料级证据。
2. **K_AT 的真实完整指令集**：社区记录覆盖笔控、纸张、换纸动作；其余（如 SD 卡文件指令）未逐一验证。
3. **KDraw ESP 私有上传协议**：APK 资源证实"脱机上传"功能存在，但公开资料没有完整抓包包格式；因此 TSIG 不声称实现其私有格式，只提供 TSIG-OFF 与可编辑的文本上传模板。
4. **gfont `enjoy` 容器**：仅一个公开逆向来源，TSIG 以宽松解析 + 失败回退处理。
5. **`priority` 与部分字库尾部字段**：不同实现有差异，解析器采用"剩余 ≥4 字节则读取"的兼容策略。

## 4. 验证方法（可复现）

```bash
# 1) gfont 样本解析（需要 samples 中的字体或解包 APK 后 assets/fonts/*.gfont）
python3 tools/gfont_probe.py path/to/font.gfont

# 2) 反编译
#    GitHub Actions → Actions → Decompile KDraw APK → Run workflow
#    产物：artifact "kdraw-decompile-<run>"（apktool/ + dexdump/ + jadx/ + SUMMARY.md）

# 3) 协议一致性
cd app && flutter test
```

## 5. 引用与致谢

- GRBL: https://github.com/gnea/grbl
- Marlin: https://github.com/MarlinFirmware/Marlin
- EiBotBoard: https://evil-mad.github.io/EggBot/ebb.html
- CNCDraw: https://github.com/jiangmuran/CNCDraw
- writing-machine: https://github.com/firefly55510/writing-machine
- kdraw-gfont-tools: https://github.com/ZLF0621/kdraw-gfont-tools
- gfont-print-studio: https://github.com/ankunding2006/gfont-print-studio
- kvenjoy_utils: https://github.com/yingyinbuzz/kvenjoy_utils

所有第三方实现的知识产权归其作者所有；TSIG 仅引用其公开结论并标注来源。

## 6. CI 实测记录（2026-12-22）

| 项目 | 结果 | 说明 |
|---|---|---|
| apktool 解包 | ✅ | 资源、Manifest、字体样本全部解出 |
| gfont 探针（CI） | ✅ | 5 个内置字库解析成功（v5/v6；元数据与字形数见 gfont 规范 §2.3） |
| 模拟器启动（API 24, TCG） | ✅ | GitHub 托管 runner 无 KVM，使用 `ANDROID_I_WANT_MY_TCG=yes`；启动约 2–3 分钟 |
| 安装 APK + 拉起 App | ✅ | `adb install` 成功，`SplashActivity` 进入任务栈，进程 PID 可见 |
| Frida 动态 DEX 转储 | ✅ | 自定义内存扫描器（`tools/frida_dex_dump.py` + `frida_dex_dump.js`，Frida 16.2.x）成功扫出 **24 个 DEX 镜像**（最大约 10.1 MB），落盘至 `analysis/dexdump/mem_*.dex` |
| jadx 反编译 | ✅ | 从内存 DEX 反编译出 **2089 个 Java 文件**（`analysis/jadx`）。部分内存快照有 checksum 告警（进程并发修改/GC），jadx 仍读取了可解析部分 |

**关键实现点（可复现）**：

1. 该 APK 使用 360 加固（`com.stub.StubApp` + `libjiagu*.so`），壳 DEX 只有 4 个类；真实业务 DEX 在启动后由 native 层解密并映射到内存。
2. GitHub 托管 Linux runner 无嵌套 KVM，模拟器需 `ANDROID_I_WANT_MY_TCG=yes` 走 TCG 软件仿真；选择 API 24 AOSP x86_64 镜像可稳定启动（API 30/31 在 TCG 下 system_server 会发生 watchdog/DeadSystem）。
3. reactivecircus/android-emulator-runner 的 `script` 会按行用 `/usr/bin/sh -c` 逐条执行，因此多行脚本必须放进 `tools/emulator_dump.sh`，由 action 单行调用。
4. `frida-dexdump` 在该镜像上因 `unable to find libdl.so in the target process` 无法 attach，因此实现了不依赖 libdl 的纯内存扫描器：枚举 `r--`/`rw-` 映射、`Memory.scanSync` 匹配 `dex\n0` 魔数、读取头部 `file_size`、`Memory.readByteArray` 回传并在 host 侧落盘。

**结论**：CI 已完整跑通「静态解包 → 字体解析 → 模拟器运行 → Frida 内存 DEX 转储 → jadx 反编译」链路，核心逻辑（2089 个 Java 文件）可在 Actions artifact 中下载复核。TSIG 的 gfont 规范与协议白皮书仍采用“样本二进制（A）+ 多开源实现交叉（B）+ 明确标注的扩展（C）”三级证据体系。