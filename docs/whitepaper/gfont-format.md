# `.gfont` 字库格式规范

> 适用于奎享 KDraw / Kvenjoy 写字机 `.gfont` 字库（版本 v3–v8 与 `enjoy` 明文容器）。  
> 证据级别：**A（样本二进制直接验证）** + **B（多个开源实现交叉验证）**。  
> 本文档由 TSIG 项目维护；参考实现见 `app/lib/core/gfont/` 与 `tools/gfont_probe.py`。

## 1. 总览

`.gfont` 是"逐字 ZIP 打包 + 头部元数据"的单线笔画字库。它只保存**笔画折线/贝塞尔轨迹**（不保存填充轮廓），因此天然适合写字机、绘图仪与激光雕刻。文件采用**大端序（Big-Endian）**。

```text
.gfont
├── 文件头（8 字节）：u32 version + u32 headerLen
├── 头部块（headerLen 字节）：明文或 TEA-CBC 加密的元数据
│   ├── vendor / type / name / author / description / boundary / glyphCount
│   └── password (v2+) / unknown raw (v4+) / uuid (v7+)
├── 非压缩字形区（numNonZipped × Glyph；旧版实际常见 0 或 30 个）
└── ZIP 区：每个条目名 = Unicode 十进制码点（如 "27704" = 永）
    └── 条目内容 = Glyph（u16 码点 + 坐标数组 + 命令数组）
```

**版本差异**：

| 版本 | 头部 | 说明 |
|---|---|---|
| v3 | 明文 | 旧版官方字库；头部可能就是 `enjoy` 风格的容器（见 §5） |
| v5 | TEA-CBC 加密（版本号 ≥5） | KDraw 常见；本仓库样本中 1 个 v5 |
| v5+（加密头） | 8 字节版本 + 4 字节 headerLen + 加密块 | 样本 `blood8真迹` |
| v6 | 加密头 | 样本 `blood8-2`、`blood8`、`如果梦万国库`、`陈继世完整版` |
| v7/v8 | 加密头 + uuid | 新版用户字库；旧解析器已支持字段 |
| `enjoy`（明文，新版） | 5 字节魔数 `enjoy` + 4 个字符串 + 缩放值 + 预览记录 | 新版官方字库；见 §5 |

> 说明：`kvenjoy_utils` 的旧解析器把 v5+ 的 `headerLen` 之后的数据当作加密头；`CNCDraw` 的 reader 也是同一结构。`enjoy` 明文容器来自 `ZLF0621/kdraw-gfont-tools` 对较新官方字库的逆向记录（B 级），TSIG 同时实现两种。

---

## 2. 文件头与加密元数据（v5–v8）

### 2.1 字节布局

| 偏移 | 类型 | 字段 | 说明 |
|---|---|---|---|
| 0 | u32 BE | `version` | 3 / 5 / 6 / 7 / 8 |
| 4 | u32 BE | `headerLen` | 仅 `version >= 5`：后续加密头的字节长度（通常为 8 的倍数） |
| 8 | u8[headerLen] | `headerBlock` | `version >= 5` 时为 TEA-CBC 密文；否则为明文 |

### 2.2 TEA-CBC 加解密

- 算法：**16 轮 TEA**（Tiny Encryption Algorithm），大端 32 位字，delta = `0x9E3779B9`。
- 模式：**CBC**；加密前的填充方案为：

```text
plainBuf[0] = 0x20 | padSize        // padSize = (8 - ((len(plain) + 10) % 8)) % 8
plainBuf[1..] = 随机字节（padSize+2 个，范围 50..127）
plainBuf += plain
plainBuf += 0 填充到 8 字节对齐
```

- 每块：`C_i = TEA_Encrypt(P_i XOR C_{i-1}) XOR P_{i-1}`（`P_{-1}=C_{-1}=0`），解密为逆过程；详见 `kvenjoy/cipher.py` 与 `cncdraw/gfont/tea_cipher.py`。
- **密钥**（16 字节，ASCII 数字）：

```text
01 09 08 09 00 08 02 06 01 09 09 02 00 08 02 08
```

> 该密钥来自 `kvenjoy_utils` 与 `CNCDraw` 两个独立实现，且已用本仓库 5 个样本验证通过，可信度 A/B。

- 解密后明文的前 10–17 字节是填充/校验（`0x20 | padSize` + 随机盐），随后才是头部字段。

### 2.3 头部明文字段

按顺序（字符串均为 `u16 BE 长度 + UTF-8 字节`，**不是** Java modified UTF-8）：

| 字段 | 类型 | 版本 | 说明 |
|---|---|---|---|
| `vendor` | UTF 字符串 | all | 如 `kvenjoy`、`xiongzai` |
| `type` | u32 | all | 字体类型枚举：0=中文2500、1=none、2=英文、3=中文3500、4=中文6900（不同实现略有差异） |
| `name` | UTF 字符串 | all | 字体名（如 `blood8`） |
| `author` | UTF 字符串 | all | 作者 |
| `description` | UTF 字符串 | all | 描述 |
| `boundary` | u32 | all | 缩放参考/边界值（样本为 600 或 800） |
| `glyphCount` | u32 | all | 字形总数（应与 ZIP 条目数大致一致） |
| `password` | UTF 字符串 | ≥2 | 旧版密码字段（样本中为 `326430` 或空） |
| `unknown` | raw 字符串（u16 长度 + 字节） | ≥4 | 保留字段 |
| `uuid` | UTF 字符串 | ≥7 | 新版本 UUID |

**样本实测**（TSIG 使用独立解析器验证）：

| 文件 | 版本 | vendor | type | name | author | desc | boundary | glyphs | password |
|---|---|---|---|---|---|---|---|---|---|
| `blood8-2_kvenjoy_blood8.gfont` | 6 | kvenjoy | 3 | blood8-2 | blood8 | (空) | 800 | 6728 | 326430 |
| `blood8_kvenjoy_blood8.gfont` | 6 | kvenjoy | 3 | blood8 | blood8 | (空) | 800 | 6900 | 326430 |
| `blood8真迹_kvenjoy_blood8.gfont` | 5 | kvenjoy | 2 | blood8真迹 | blood8 | 原来笔真迹 | 800 | 8604 | (空) |
| `如果梦万国库_kvenjoy_如果梦.gfont` | 6 | kvenjoy | 4 | 如果梦万国库 | 如果梦 | 飘樱系列字库 | 600 | 12806 | (空) |
| `陈继世完整版_kvenjoy_1.gfont` | 6 | kvenjoy | 4 | 陈继世完整版 | 1 | (空) | 600 | 6917 | (空) |

### 2.4 非压缩字形区

旧版 `Font.load` 在 ZIP 区之前读取：

```text
u32 numNonZipped
for i in 0..numNonZipped: Glyph
```

- `kvenjoy_utils` 的读取器注释称 "at most 30"；样本 `陈继世完整版` 头部后可见 `0x0000001e`（=30），对应 30 个非压缩字形。
- **注意**：ZIP 数据必须从最后一个非压缩字形之后开始。解析器必须按 `numNonZipped` 精确定位，不能假设 ZIP 紧跟在头部之后。
- 写回时建议保持原值与原字形；新建字库可令 `numNonZipped = 0`。

---

## 3. 字形（Glyph）编码

每个字形（ZIP 条目内容或非压缩区）：

```text
u16   codepoint          // Unicode 码点（BMP；>U+FFFF 不支持，需用 tfont）
u32   floatCount         // = 2 × 点数（不含 Bezier 额外控制点时）
f32   coords[floatCount] // 大端 IEEE 754，x,y 交替
u32   cmdCount
u8    cmds[cmdCount]
u32   priority           // 旧版 reader 中称为 priority/size；部分写入器省略该字段
```

**命令数组**（每个命令对应一组坐标）：

| 命令 | 含义 | 消耗坐标数 |
|---|---|---|
| `0x00` | 新笔画起点（MoveTo / 抬笔） | 2（x, y） |
| `0x01` | 续笔直线点（LineTo） | 2（x, y） |
| `0x02` | 三次贝塞尔曲线（控制点 1、控制点 2、终点） | 6（cx1, cy1, cx2, cy2, x, y） |

> `0x02` 出现在 `kvenjoy_utils/kvenjoy/graph.py` 的 `Stroke.load_list`，是旧版 `CNCDraw` 简化解析器未覆盖的能力；TSIG 完整支持并在写回时保留。
>
> **尾部 `priority` 的争议**：`kvenjoy_utils` 写回时**不写** `priority`，而 `CNCDraw` 读取器文档称末尾有 4 字节 priority。TSIG 解析时做兼容：`cmdCount` 与 `floatCount/2` 可能因贝塞尔而不等；按命令解析完坐标后若剩余 ≥4 字节，视为 `priority` 读取，否则为 0。写回默认不写（与 `kvenjoy_utils` 一致），除非用户选择"保留 priority"。

**坐标约定**：

- 浮点单位由字库决定；y 轴向下（屏幕/机器坐标），x 以 0 为中心；字高约 400–700。
- 排版缩放：`scale = fontSize / head.boundary`（推荐；`boundary` 也用于字体列表的统一大小）。不同字库数据范围差异大，UI 必须允许用户调节"字号"。
- 笔画顺序 = 命令数组中笔画出现的顺序；**不是**笔顺，也不保证相同。

---

## 4. ZIP 区

- 标准 ZIP（DEFLATE），条目名是**十进制 Unicode 码点字符串**：`27704` = 永。
- 允许目录条目（如 `__MACOSX`、`fonts/`）存在；解析器必须只处理能被 `int.parse` 的条目名，忽略其余。
- 大写十六进制或前导零的条目名也可兼容（如 `004E00`）；写回统一用十进制无前导零。
- 相同码点重复条目：以**最后一个**为准，并记录警告。
- 建议 UTF-8 文件名标志；兼容旧 ZIP 的 ASCII 名称。

---

## 5. `enjoy` 明文容器（新版，B 级）

来自 `ZLF0621/kdraw-gfont-tools/docs/gfont格式文档.md` 的逆向记录。布局：

```text
8 字节旧文件头（u32 version=3? + u32 unknown）
"enjoy"                      5B ASCII
u32 字符串数量（应为 4）
4 × [u16 len + UTF-8]        名称 / 作者 / 描述 / 空串
u16 缩放参考值 X
u16 0
u16 字符数
u16 0
u32 预览记录数 N
N × 预览记录:
    u16 码点
    u32 浮点个数 M
    f32[M]（x,y 交替）
    u32 点数
    u8[点数] 标志（0x00 段首，0x01 续笔）
ZIP 数据 ...
```

- 该格式没有 TEA 加密头，元数据以 `enjoy` 魔数开头；解析时先尝试旧格式，若失败则在文件中搜索 `enjoy` 并尝试按 §5 解析。
- 缩放：`size ∝ 数据范围 / X`；官方字库常用 X 校准（hanzi-writer 数据校准约 650）。
- 预览记录是字体选择列表中的示例笔画，不是完整字形；字形仍来自 ZIP。
- 可信度 B（单一逆向来源 + 样例）；TSIG 以宽松模式解析并在失败时提示用户。

---

## 6. 解析器算法（伪代码）

```python
def parse_gfont(data):
    version = u32be(data, 0)
    off = 4
    if version >= 5:
        header_len = u32be(data, off); off += 4
        header = tea_cbc_decrypt(data[off:off+header_len], KEY)
        off += header_len
        meta = parse_meta(header)        # 见 §2.3
    else:
        # 可能为明文 enjoy 容器或旧明文头
        if data[8:13] == b'enjoy' or b'enjoy' in data[:64]:
            meta, zip_start = parse_enjoy(data)
            return load_zip(data[zip_start:], meta)
        meta = parse_meta(data[off:]); off += meta.header_bytes
    n = u32be(data, off); off += 4
    nonzipped = []
    for _ in range(n):
        g, off = parse_glyph(data, off)
        nonzipped.append(g)
    zip = ZipFile(BytesIO(data[off:]))
    glyphs = nonzipped
    for name in zip.namelist():
        if name.isdigit():
            glyphs.append(parse_glyph(zip.read(name)))
    return Font(meta, glyphs)
```

**关键校验**：

1. `version` 不在 {3,5,6,7,8} 且不是 `enjoy` → 报 `InvalidMagic`，不要盲目尝试。
2. 解密头的首字节低 3 位是 `padSize`；明文提取为 `plain[3+padSize : 3+padSize+plainSize]`。若解密后首字节不符合 `0x20|pad`，说明密钥/格式不符。
3. `glyphCount` 与 ZIP 条目数不一致时给出警告而非失败（部分字库含重复/过滤项）。
4. 任何坐标/命令越界立即报错，不得 panic。

**写回**：

- 保留原始 `version` 与头部字段；`version >= 5` 时重新 TEA-CBC 加密，`headerLen` 为密文长度。
- ZIP 用 DEFLATE 重新打包；条目顺序保持原顺序（对预览无影响）。
- 非压缩字形区：保留原数量与内容；若新增字形，仅写入 ZIP。

---

## 7. 与 tfont 的转换

TSIG 的 `.tfont` 是随机访问的明文轨迹字体（详见 `app/lib/core/tfont/`）：

```text
magic "TFONT\x01" | u16 unitsPerEm | u8 flags(bit0 y_down) | u16 nameLen
name | u32 glyphCount | index[glyphCount] {u32 cp, u32 offset, u32 length}
glyph block: i16 advance | u16 strokeCount | stroke[] {u16 pointCount | (i16 x, i16 y)*}
```

- gfont → tfont：贝塞尔曲线按容差展平为折线；坐标取整到 1000 units/em；>U+FFFF 不支持（gfont 本身不支持）。
- tfont → gfont：恢复折线为 LineTo；码点必须 ≤ 0xFFFF。
- 类型：v5 加密头 + 标准 ZIP；`boundary` 默认 1000。

---

## 8. 与其它参考实现的差异

| 实现 | 头部 | 字形 0x02 | priority | 备注 |
|---|---|---|---|---|
| `kvenjoy_utils` | TEA-CBC 解密；字段最全（含 v7 uuid） | 支持 | 不写 | 与样本验证通过 |
| `CNCDraw/reader.py` | TEA-CBC；字段类似 | 文档未提 | 读取 | 解析逻辑参考 |
| `gfont-print-studio` | v5 固定 88 字节元数据（`GFontPrintStudio` 标识）+ 预览区 | — | — | 面向 WriteStudio 的变体，与 KDraw 样本不同 |
| `ZLF0621/kdraw-gfont-tools` | `enjoy` 明文容器 | — | — | 新版头部逆向 |
| TSIG | 全部支持（v3–v8 + enjoy）；宽松兼容 | 支持 | 可选保留 | 见 `lib/core/gfont/` |

> 本表中的 `gfont-print-studio` 使用其自有的 v5 元数据块（88 字节）与 WriteStudio 光学规范；TSIG 解析时若发现 `version==5 && headerLen==88` 且内容含 `GFontPrintStudio`，应回退到该变体并提示"WriteStudio 兼容模式"。

---

## 9. 安全与版权

- `.gfont` 是创作字库的载体，可能包含作者署名与授权信息；TSIG 只做本地解码与格式转换，不上传、不破解授权校验。
- 字体作者可用的字段：`author`、`description`、`password`、`uuid`；TSIG 写回时保留这些字段，除非用户明确编辑。
- 分发的示例字库必须确认授权；仓库 `samples/` 中的 KDraw APK 仅用于兼容性研究，不包含在 Flutter 应用发布包中。
