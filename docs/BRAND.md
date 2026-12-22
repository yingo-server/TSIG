# 品牌手册 · TSIG

## 1. 名称与释义

- **TSIG**：**T**ransmuting **S**tone **I**nto **G**old —— **点石成金**。
- 中文名：**点石成金**；英文名：**TSIG**；产品全称：**TSIG 点石成金**。
- 一句话：**把一块沉默的石头，写成一行有温度的字。**
- 延展文案：
  - 纸短情长，落笔成金。
  - 不必声张，字会发光。
  - 墨落成金，一纸春秋。
  - 写字机不该只是"打字的机器"，它该是书桌上一方小小的金石场。

## 2. 视觉识别

| 元素 | 规范 |
|---|---|
| 墨黑 `ink` | `#15120E`（主背景/文字） |
| 宣纸白 `paper` | `#F6F1E7`（浅色背景） |
| 鎏金 `gold` | `#C9A227`（强调、描边、选中） |
| 淡金 `goldLight` | `#F3D98B`（渐变高光） |
| 深金 `goldDeep` | `#8E6B14`（渐变暗部） |
| 朱砂 `cinnabar` | `#C2402A`（印章、危险、重要提示） |
| 青玉 `jade` | `#3F6B5A`（成功、连接） |

- **Logo**：方印轮廓 + 金色圆环；"石"字穿过金色箭杆化为"金"；底部 `TSIG` 字标。见 `branding/logo.svg`。
- **Banner**：墨色底、金环印章、金色字标与代码雨（G-code 片段）。见 `branding/banner.svg`。
- **图形语言**：圆环（笔尖轨迹）、方印（落款）、细金线（纸纹/走笔线）。
- **字体**：中文标题用宋体/Noto Serif SC（碑帖感），正文用系统无衬线；数字/代码用等宽。
- **图标体系**：
  - 模块/场景：**Lawnicons**（`assets/icons/lawnicons/`，Apache-2.0）
  - 动作/按钮：**Font Awesome Free**（`font_awesome_flutter`，CC BY 4.0 / OFL / MIT）
  - 工具细项：**Material Design Icons**（`material_design_icons_flutter`，Apache-2.0）

## 3. 语调

- 克制、具体、有画面感；不喊口号，不用"颠覆/赋能/生态化反"。
- 文案里可以出现墨、纸、金石、走笔、抬笔、落款；避免"科技感满满"的空话。
- 错误提示说人话：告诉用户"哪一步没成、机器现在怎么样、下一步能做什么"。

## 4. 应用图标

- 自适应图标前景：`branding/logo.svg` 中央圆环与"石→金"；背景：墨黑纯色。
- 桌面/移动图标：由 `branding/logo.svg` 导出各尺寸 PNG（Android 自适应图标、Windows ico、macOS icns）。

## 5. 仓库宣发

- **GitHub 简介**：`TSIG · 点石成金 — KDraw/写字机 gfont 字库工坊、GRBL 一等公民的固件兼容层、包罗万象的工具箱与全平台 Flutter 终端。`
- **Topics**：`flutter`, `gfont`, `kdraw`, `grbl`, `plotter`, `writing-machine`, `protocol`, `reverse-engineering`, `cnc`, `pen-plotter`
- **发布标题模板**：
  - `TSIG v0.1.0 · 点石成金 — 第一炉金`
  - 摘要：gfont v5/v6 + enjoy；GRBL/Marlin/K_AT/EBB 兼容层；TSIG-OFF 帧；12 件工具箱首发。
- **社交短文案**：
  > 写字机上位机，终于不只是一个"发送 G-code 的窗口"。  
  > TSIG 点石成金：读 gfont、排好版、算好路、连上 GRBL，再把春联、信纸、请柬和 G-code 分析器一起装进你的手机和桌面。  
  > Transmuting Stone into Gold.
- **演示入口**：优先使用原生 Android / 桌面客户端；README 顶部放 Banner + 徽章 + 下载链接。
