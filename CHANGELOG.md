# Changelog

## v0.2.2 — 2026-12-26

### 在线字库（与奎享雕刻同一套后端）
- 移植 KDraw 1.9.2 请求加解密（`KvenjoyCipher`）与 `KvenjoyApi`：
  - 登录 `POST /kvenjoyweb/cgi_bin`（TEA-CBC 自定义码表 + 16 字节随机 key 前缀）
  - 列表 `GET /kvenjoyweb/drawsoftdo?act=3&order=&page=&filter=`
  - 下载/预览字库 URL，直接导入 `WorkspaceController` 并持久化
- 字库工坊新增「在线字库」页：账号/密码/验证码登录、热门/点赞/最新、搜索、下载导入。
- 用真实服务器响应验证了解密与登录错误解码（账号或密码错误）。

### 全局急停
- `MaterialApp.builder` 全局覆盖层：所有页面右下角固定「急停」按钮，无需确认。
- `DeviceService.emergencyStop()`：中止本地作业、停轮询、禁止自动重连、按固件发送停机指令：
  - GRBL：`!`（进给保持）+ `0x18`（软复位）
  - Marlin / K_AT：`M410` + `M112`
  - EBB：`ES`
  - Raw：`!`
- 进入「已急停 / 急停」状态并写日志；全局按钮不依赖当前页面或导航栈。

### 修复
- 演示字库 boundary 调整到 600，默认文案改为点石成金中文，移动端预览不再糊成小点。
- 表单标签固定在输入框上方，工具页更紧凑；首页改为紧凑工作台（无营销大字）。
- 应用栏标题/快捷入口压缩，避免手机端换行溢出。

## v0.1.0 · Unreleased — MD3E 重制

### 架构 v2（2026-12-25）
- OGL 风格五层：`kernel / platform / base / domain / surface`，每层一座桥（BaseBridge / DomainBridge / SurfaceBridge）与模块生命周期（拓扑 boot、重复/缺依赖/成环校验、启动失败逆序回滚）。
- L3 四子层：`view / controller / core / pages`，`surface/types.dart` 与 `core/dto.dart` 类型门面；新增门禁 `tools/layer_audit.py`、`tools/surface_audit.py`（CI 强制）。
- 持久化打通：设置、工作区、工程、字库索引与二进制；设置页/工程页全部真实控件；坏数据宽容回落并记录。
- 平台工程入库：`android/ ios/ linux/ macos/ windows/`；Android 清单（INTERNET / ACCESS_NETWORK_STATE / USB Host / device_filter）、Android USB 串口 `usb_serial`（运行时权限请求与拒绝提示）、macOS 沙盒权限、iOS 本地网络说明。
- `flutter_libserialport` 本地 vendor 并修复 `jcenter()`；CI 不再修改 pub cache，不再临时 `flutter create`。
- TSIG-OFF/1 帧编解码实现：16 字节头、IEEE CRC32、HELLO/JOB_CHUNK/STATUS/ACK/NACK、流式拆帧；8 项单测。
- 设备服务：RTT 实测、指数退避自动重连（最多 5 次；USB 权限拒绝不重试）、WebSocket 连接 5 秒超时。
- 测试：40 项本地全部通过（`flutter test`）；`flutter analyze` 0 issues。


### 展示层（MD3E）
- 依赖迁移 `material_ui`，`Typography.material2025`、`StyleVariant.material3Expressive`（全部按钮族/FAB/IconButton）、`ColorScheme.fromSeed(DynamicSchemeVariant.expressive)`。
- 新增 `lib/ui/` 设计系统 10 个子层：tokens、motion、foundation、inputs、feedback、layout、data、components、charts、domain（约 4,500 行）。
- 全部 11 个页面重写：首页 Dashboard、创作台、字库工坊、字体样张、机器控制、机器诊断、工具箱、作品工程、设置、指南、更多。
- 工具箱扩展至约 420 件：生成式计算器 200+、参考速查 50+、核对清单 35+，全部 MD3E 组件实现。
- Flutter 代码规模约 40,000 行（68 文件），UI 相关约 36,000 行。

### 协议与文档
- 白皮书补充 MD3E 展示层架构、可信度分级与 CI 实测记录。

---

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
- 传输：Mock 仿真器、TCP、WebSocket、串口（flutter_libserialport）、平台条件导入。
- 设备服务：握手、状态轮询、点动、回原点、设原点、抬/落笔测试、设置同步、遥测、控制台。

### 界面与品牌
- 自适应外壳：手机底部导航、桌面 NavigationRail；明暗主题（墨黑 / 宣纸 / 鎏金）。
- 页面：首页、创作台、字库工坊、机器控制、工具箱、更多与关于。
- 工具箱 12 件：纸张规格库、模板与文案、文本统计、字库体检、G-code 分析器、轨迹模拟器、时间估算器、笔画排序优化、单位换算、坐标与轴变换、固件兼容矩阵、关于与协议。
- 图标体系：Lawnicons（模块）+ Font Awesome（动作）+ Material Design Icons（工具）。
- 品牌：Logo、Banner、`docs/BRAND.md`、仓库宣发文案。

### 工程
- `decompile.yml`：apktool + Android 模拟器 + Frida dexdump + jadx，产物 artifact。
- `flutter-ci.yml`：analyze / test / Linux·Android·Windows·macOS 构建 / 构建产物 artifact。
- 文档：通信协议白皮书、gfont 格式规范、可信度与来源、架构设计、功能总表。
- 测试：gfont/TEA/tfont 单测、方言编译、行解析、字符计数预算、排版分页与路径规划单测。
