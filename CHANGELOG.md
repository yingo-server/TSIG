# Changelog

## v0.1.0 — 2026-12-20 · 第一炉金

### 字库
- gfont v3–v8 解析：TEA-CBC 头部解密、ZIP 字形、命令 0/1/2（含三次贝塞尔展平）、非压缩字形区、`enjoy` 明文容器宽松解析。
- gfont 写回（v6 TEA-CBC + ZIP）、字库重打包、元数据编辑接口。
- tfont 随机访问轨迹字体（读写、gfont ⇄ tfont 转换）。
- 字库体检：缺字、重复码点、空字形、解析警告、包围盒与中位字高。

### 排版与规划
- 文本排版引擎：字号、行距、字距、对齐、分页、分栏、格子（田字格/米字格）、随机抖动、混排缺字检测。
- 路径规划：缩放/旋转/镜像/轴交换/偏移、RDP 抽稀、最近邻笔画排序（可选）、走笔/空走统计与时间估算。

### 协议与设备
- 固件兼容层：`FirmwareDialect` 契约 + GRBL（一等公民）、Marlin、K_AT、EBB、Raw。
- 行协议解析：`ok` / `error:N` / `ALARM:N` / `<...>` 状态 / `Resend:N` / `paper ready` / EBB。
- 流式发送：GRBL 字符计数（127 字节预算）、逐行 ACK、定时模式、检查点、暂停/恢复/停止、重发统计。
- 传输：Mock 仿真器、TCP、WebSocket、串口（flutter_libserialport）、Web 条件导入。
- 设备服务：握手、状态轮询、点动、回原点、设原点、抬/落笔测试、设置同步、遥测、控制台。

### 界面与品牌
- 自适应外壳：手机底部导航、桌面 NavigationRail；明暗主题（墨黑 / 宣纸 / 鎏金）。
- 页面：首页、创作台、字库工坊、机器控制、工具箱、更多与关于。
- 工具箱 12 件：纸张规格库、模板与文案、文本统计、字库体检、G-code 分析器、轨迹模拟器、时间估算器、笔画排序优化、单位换算、坐标与轴变换、固件兼容矩阵、关于与协议。
- 图标体系：Lawnicons（模块）+ Font Awesome（动作）+ Material Design Icons（工具）。
- 品牌：Logo、Banner、`docs/BRAND.md`、仓库宣发文案。

### 工程
- `decompile.yml`：apktool + Android 模拟器 + Frida dexdump + jadx，产物 artifact。
- `flutter-ci.yml`：analyze / test / Web·Linux·Android·Windows·macOS 构建 / Pages 演示。
- 文档：通信协议白皮书、gfont 格式规范、可信度与来源、架构设计、功能总表。
- 测试：gfont/TEA/tfont 单测、方言编译、行解析、字符计数预算、排版分页与路径规划单测。
