/// TSIG guides — onboarding, protocol, gfont, brand, changelog, licenses.
library;

import 'package:material_ui/material_ui.dart';

import '../../view/data/tsig_data.dart';
import '../../view/foundation/tsig_buttons.dart';
import '../../view/foundation/tsig_surface.dart';
import '../../view/layout/tsig_layout.dart';
import '../../view/tokens/tsig_tokens.dart';
import '../../view/tokens/tsig_tones.dart';
import '../../view/brand/tsig_brand.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _index = 0;

  static const _slides = [
    _OnboardSlide(
      icon: Icons.auto_awesome,
      title: '点石成金',
      subtitle: 'Transmuting Stone into Gold',
      body: '把一块沉默的石头，写成一行有温度的字。TSIG 是写字机与笔式绘图机的全平台创作终端，用 Material 3 Expressive 构建每一处界面。',
      chips: [('MD3E', TsigTone.primary), ('点石成金', TsigTone.tertiary)],
    ),
    _OnboardSlide(
      icon: Icons.font_download_outlined,
      title: '字库工坊',
      subtitle: 'gfont v3–v8 + enjoy + tfont',
      body: '解析 KDraw / 奎享单线字库：TEA-CBC 加密头、ZIP 字形、贝塞尔命令与字形体检；支持 gfont 写回与 tfont 随机访问字体。',
      chips: [('gfont', TsigTone.primary), ('tfont', TsigTone.secondary), ('体检', TsigTone.tertiary)],
    ),
    _OnboardSlide(
      icon: Icons.print_outlined,
      title: 'GRBL 一等公民',
      subtitle: 'GRBL · Marlin · K_AT · EBB · Raw',
      body: '统一方言兼容层：字符计数流控、逐行 ACK、暂停恢复、断点检查点与 Mock 模拟器。所有连接方式都走同一套动作模型。',
      chips: [('GRBL 字符计数', TsigTone.primary), ('Mock', TsigTone.secondary), ('多固件', TsigTone.tertiary)],
    ),
    _OnboardSlide(
      icon: Icons.handyman_outlined,
      title: '包罗万象的工具箱',
      subtitle: '排版 · 纸张 · G-code · 机器 · MD3E',
      body: '从 93 种纸张、53 个模板到 G-code 分析、轨迹模拟、单位换算、轴校准与 MD3E 组件画廊，一个应用装下整张书桌。',
      chips: [('工具箱', TsigTone.primary), ('离线优先', TsigTone.secondary), ('全平台', TsigTone.tertiary)],
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_index >= _slides.length - 1) {
      Navigator.of(context).pop();
      return;
    }
    _controller.nextPage(duration: TsigDurations.medium, curve: TsigMotionCurves.emphasized);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: TsigSpace.lg, vertical: TsigSpace.sm),
              child: Row(
                children: [
                  const BrandMark(size: 32),
                  TsigSpace.hSm,
                  Text('TSIG', style: theme.textTheme.titleMediumEmphasized?.copyWith(letterSpacing: 1.5)),
                  const Spacer(),
                  TsigTextButton(label: '跳过', onPressed: () => Navigator.of(context).pop()),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => _SlideView(slide: _slides[i]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(TsigSpace.xl, TsigSpace.sm, TsigSpace.xl, TsigSpace.xl),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        for (var i = 0; i < _slides.length; i++)
                          AnimatedContainer(
                            duration: TsigDurations.medium,
                            curve: TsigMotionCurves.emphasized,
                            margin: const EdgeInsets.only(right: TsigSpace.xs),
                            width: i == _index ? 28 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _index ? scheme.primary : scheme.outlineVariant,
                              borderRadius: TsigShapes.rPill,
                            ),
                          ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: _next,
                    icon: Icon(_index == _slides.length - 1 ? Icons.check : Icons.arrow_forward),
                    label: Text(_index == _slides.length - 1 ? '开始创作' : '下一步'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

abstract final class TsigMotionCurves {
  static const Curve emphasized = Cubic(0.2, 0.0, 0.0, 1.0);
}

class _OnboardSlide {
  final IconData icon;
  final String title;
  final String subtitle;
  final String body;
  final List<(String, TsigTone)> chips;

  const _OnboardSlide({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.chips,
  });
}

class _SlideView extends StatelessWidget {
  final _OnboardSlide slide;
  const _SlideView({required this.slide});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(TsigSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TsigSpace.vXl,
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(28),
            ),
            alignment: Alignment.center,
            child: Icon(slide.icon, size: 48, color: scheme.onPrimaryContainer),
          ),
          TsigSpace.vXl,
          Text(slide.title, style: theme.textTheme.displaySmallEmphasized),
          TsigSpace.vSm,
          Text(slide.subtitle, style: theme.textTheme.titleMedium?.copyWith(color: scheme.primary, letterSpacing: 1.1)),
          TsigSpace.vLg,
          Text(slide.body, style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant, height: 1.6)),
          TsigSpace.vXl,
          Wrap(
            spacing: TsigSpace.sm,
            runSpacing: TsigSpace.sm,
            children: [for (final c in slide.chips) TsigPill(c.$1, tone: c.$2)],
          ),
        ],
      ),
    );
  }
}

class ProtocolDocPage extends StatelessWidget {
  const ProtocolDocPage({super.key});

  static const _sections = [
    (
      '七层参考模型',
      'L0 物理（USB CDC / UART / Wi-Fi / BLE）→ L1 传输（Serial / TCP / UDP / WebSocket / Mock）→ L2 帧（文本行 / TSIG-OFF）→ L3 方言（GRBL / Marlin / K_AT / EBB / Raw）→ L4 引擎（排版 / 路径 / G-code IR）→ L5 作业（分块 / 检查点 / 进度）→ L6 应用（创作台 / 工具箱）。'
    ),
    (
      'GRBL 方言',
      '握手：读取 Grbl 横幅并发送 \$\$。笔控：Servo/Laser M3 S{power} 与 M5，Stepper G1 G90 Z，Servo_bachin M3 S{up/down}。状态：? 返回 <State|MPos:x,y,z|FS:...>。实时命令：! 暂停、~ 继续、0x18 软复位（仅在显式强制复位时）。'
    ),
    (
      'Marlin / K_AT 方言',
      '握手：M115，响应含 FIRMWARE_NAME:Marlin；含 K_AT 时判定为奎享自动换纸主板。流控为逐行 ok + Resend:N。笔控：Servo M280 P0 S，Stepper G1 Z，EStepper G1 E，Fan M106/M107。K_AT 固定抬笔 G1G90 E0.2 F4000、落笔 G1G90 E6 F4000，并监听 paper ready。'
    ),
    (
      'EBB 方言',
      '握手：V / R。运动：XM,{duration},{dxSteps},{dySteps}，默认 100 步/mm，速度上限 25000 步/秒，常驻小数步累加器。笔控：SP,0/1,{delayMs}。流控：按 XM 应答时长维护运动队列水位。'
    ),
    (
      '字符计数流控',
      'GRBL 1.1 的 RX 缓冲为 128 字节，保留 1 字节 → 可用预算 127 字节。每发送一行扣除 len(line)+1（含换行符）；收到 ok 后按 FIFO 队首行归还预算；error / ALARM 时停止发送并保留检查点。'
    ),
    (
      '断点续写',
      '每收到 ok 推进 ackedIndex 并记录检查点。断线或错误后重新握手、应用设置，然后从 ackedIndex+1 继续。每 500 行记录一次关键帧（行号、坐标、笔状态），恢复时从最近关键帧重发。'
    ),
    (
      'TSIG-OFF 帧协议',
      '16 字节头：Magic "TS"、Version、Type、Flags、Seq、Payload Length、Payload 的 CRC32。典型类型：HELLO、HELLO_ACK、PING/PONG、STATUS_REQ/STATUS、JOB_BEGIN、JOB_CHUNK、JOB_END、JOB_START、JOB_PAUSE、JOB_RESUME、JOB_ABORT、ACK/NACK、JOB_PROGRESS、JOB_DONE、RAW_LINE。默认最大帧 1400 字节，窗口 4 块，CRC 错误回 NACK(0x01)。'
    ),
    (
      '可信度分级',
      'A 级：GRBL/Marlin/EBB 官方文档、样本二进制与 CI 反编译；B 级：至少两个独立开源实现一致；C 级：TSIG 扩展（TSIG-OFF、UDP 发现、检查点、自适应窗口）。C 级必须经能力协商并可回退。'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return TsigPageScaffold(
      title: '通信协议白皮书',
      subtitle: 'TSIG-PROTO-001 · 稳定草案 v1.0.0',
      body: SingleChildScrollView(
        padding: TsigInsets.page(TsigBreakpoints.of(MediaQuery.sizeOf(context).width)),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const TsigBanner(
                  tone: TsigTone.info,
                  title: '全文位置',
                  message: '完整白皮书位于仓库 docs/whitepaper/TSIG-Protocol-Whitepaper.md；这里展示核心章节。',
                ),
                TsigSpace.vLg,
                for (final s in _sections) ...[
                  TsigSectionCard(
                    title: s.$1,
                    child: Text(s.$2, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.65, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  ),
                  TsigSpace.vMd,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GfontDocPage extends StatelessWidget {
  const GfontDocPage({super.key});

  static const _sections = [
    (
      '文件头',
      '8 字节：u32 BE version（3/5/6/7/8）+ 仅 v5+ 的 u32 BE headerLen。v5+ 头部使用 TEA-CBC 加密，密钥为 16 个 UTF-8 数字字节：01 09 08 09 00 08 02 06 01 09 09 02 00 08 02 08。'
    ),
    (
      '加密头字段',
      '解密后依次为：vendor、type(u32)、name、author、description、boundary(u32)、glyphCount(u32)；v2+ 增加 password；v4+ 增加 unknown raw string；v7+ 增加 uuid。所有字符串长度为 u16 BE + UTF-8。'
    ),
    (
      '非压缩字形区',
      '头部之后是 u32 numNonZipped，随后 numNonZipped 个字形；之后才定位到 ZIP 区。样本字库常见 30 个非压缩字形（与 ZIP 条目重复）。'
    ),
    (
      'ZIP 字形区',
      'DEFLATE 压缩 ZIP；条目名为十进制 Unicode 码点（如 27704 = 永）。解析时忽略非数字条目；重复码点以后写覆盖并警告。'
    ),
    (
      '字形载荷',
      'u16 codepoint；u32 floatCount；float32[floatCount]（x,y 交替）；u32 cmdCount；u8[cmdCount] cmds；可选尾部 u32 priority。命令：0x00 段首、0x01 续笔、0x02 三次贝塞尔（消耗 6 个浮点：cx1,cy1,cx2,cy2,x,y）。'
    ),
    (
      'enjoy 明文容器',
      '新版官方字库使用 "enjoy" 魔数，后接字符串数量、4 个 UTF-8 字符串、缩放参考值 X、字符数、预览记录数与预览笔画，最后是 ZIP 字形区。TSIG 作为宽松模式解析，失败时回退标准格式。'
    ),
    (
      'tfont 随机访问字体',
      'magic "TFONT\\x01" + unitsPerEm + flags + name + glyphCount + index[glyphCount]{cp, offset, length} + glyph blocks{advance, strokeCount, strokes}。坐标为 16 位整数，按码点索引，支持按需加载单字。'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return TsigPageScaffold(
      title: 'gfont 格式规范',
      subtitle: 'v3–v8 + enjoy + tfont',
      body: SingleChildScrollView(
        padding: TsigInsets.page(TsigBreakpoints.of(MediaQuery.sizeOf(context).width)),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final s in _sections) ...[
                  TsigSectionCard(
                    title: s.$1,
                    child: Text(s.$2, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.65, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  ),
                  TsigSpace.vMd,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BrandGuidePage extends StatelessWidget {
  const BrandGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return TsigPageScaffold(
      title: '品牌与 MD3E',
      subtitle: 'TSIG · 点石成金 · Transmuting Stone into Gold',
      body: SingleChildScrollView(
        padding: TsigInsets.page(TsigBreakpoints.of(MediaQuery.sizeOf(context).width)),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TsigCard(
                  variant: TsigCardVariant.tonal,
                  tone: TsigTone.primary,
                  padding: const EdgeInsets.all(TsigSpace.xl),
                  child: Column(
                    children: [
                      const BrandMark(size: 88),
                      TsigSpace.vLg,
                      Text('TSIG · 点石成金', style: theme.textTheme.headlineMediumEmphasized),
                      TsigSpace.vXs,
                      Text('Transmuting Stone into Gold', style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onPrimaryContainer, letterSpacing: 1.5)),
                      TsigSpace.vLg,
                      Text(
                        '把一块沉默的石头，写成一行有温度的字。\n纸短情长，落笔成金。',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onPrimaryContainer, height: 1.6),
                      ),
                    ],
                  ),
                ),
                TsigSpace.vLg,
                TsigSectionCard(
                  title: '设计原则',
                  subtitle: 'Material 3 Expressive 唯一视觉权威',
                  child: TsigTimeline(
                    items: const [
                      TsigTimelineItem(title: '动态配色', subtitle: 'ColorScheme.fromSeed(seed #C9A227, expressive)，不写裸色值', tone: TsigTone.primary),
                      TsigTimelineItem(title: '形状刻度', subtitle: '4 / 8 / 12 / 16 / 28 dp；按钮与输入胶囊/圆角统一', tone: TsigTone.secondary),
                      TsigTimelineItem(title: '字阶', subtitle: 'Typography.material2025 的 15 级字阶 + 强调变体', tone: TsigTone.tertiary),
                      TsigTimelineItem(title: '动效', subtitle: 'Springs.expressive* + FadeForwardsPageTransitionsBuilder', tone: TsigTone.primary),
                      TsigTimelineItem(title: '组件优先', subtitle: '按钮、输入、弹层、导航全部使用 MD3E 原生组件', tone: TsigTone.secondary),
                      TsigTimelineItem(title: '可访问性', subtitle: '触控目标 ≥ 48 dp，图标带 tooltip 与语义', tone: TsigTone.tertiary),
                    ],
                  ),
                ),
                TsigSpace.vLg,
                TsigSectionCard(
                  title: '图标体系',
                  child: Column(
                    children: const [
                      TsigActionTile(leading: Icon(Icons.widgets_outlined), title: 'Material Icons', subtitle: 'MD3E 语义图标库，用于导航、动作与工具'),
                      Divider(height: 1),
                      TsigActionTile(leading: Icon(Icons.interests_outlined), title: 'Lawnicons', subtitle: 'Lawnicons（Apache-2.0）单色 SVG，用于模块身份'),
                      Divider(height: 1),
                      TsigActionTile(leading: Icon(Icons.auto_awesome), title: 'Font Awesome', subtitle: 'Font Awesome Free（CC BY 4.0 / OFL / MIT），用于细腻动作提示'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ChangelogPage extends StatelessWidget {
  const ChangelogPage({super.key});

  static const _entries = [
    ('v0.1.0', '2026-12-20', '第一炉金', [
      'gfont v3–v8 / enjoy 解析、TEA-CBC、ZIP 字形、贝塞尔展平与写回',
      'tfont 随机访问字体与 gfont ⇄ tfont 转换',
      '排版引擎、多字体回退、分页分栏、格子、手写抖动、最近邻笔画排序',
      'GRBL / Marlin / K_AT / EBB / Raw 方言兼容层与字符计数流控',
      'Mock / TCP / WebSocket / 串口传输与命令控制台',
      'MD3E 主题、字体、颜色角色、Springs 动效与 LoadingIndicator',
      '工具箱：纸张、模板、字体体检、字形画廊、G-code 分析、轨迹模拟、单位、校准、MD3E 画廊等',
      'CI 反编译（apktool + 模拟器 + 自研 Frida 内存扫描 + jadx）与多平台构建',
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    return TsigPageScaffold(
      title: '更新记录',
      subtitle: 'TSIG CHANGELOG',
      body: SingleChildScrollView(
        padding: TsigInsets.page(TsigBreakpoints.of(MediaQuery.sizeOf(context).width)),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in _entries) ...[
                  TsigSectionCard(
                    title: '${e.$1} · ${e.$3}',
                    subtitle: e.$2,
                    trailing: TsigPill(e.$1, tone: TsigTone.primary),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final line in e.$4)
                          Padding(
                            padding: const EdgeInsets.only(bottom: TsigSpace.sm),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 7),
                                  child: Container(width: 6, height: 6, decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, shape: BoxShape.circle)),
                                ),
                                TsigSpace.hSm,
                                Expanded(child: Text(line, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.45))),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TsigLicensePage extends StatelessWidget {
  const TsigLicensePage({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      ('Apache License 2.0', 'TSIG 源代码、Lawnicons、Material Design Icons'),
      ('CC BY 4.0', 'Font Awesome Free 图标'),
      ('SIL OFL 1.1', 'Font Awesome 字体文件'),
      ('MIT', 'Font Awesome 代码、部分第三方依赖'),
      ('BSD-3-Clause', 'Flutter / Dart'),
    ];
    return TsigPageScaffold(
      title: '许可与第三方组件',
      subtitle: '开源许可汇总',
      body: SingleChildScrollView(
        padding: TsigInsets.page(TsigBreakpoints.of(MediaQuery.sizeOf(context).width)),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TsigSectionCard(
                  title: 'TSIG 许可',
                  subtitle: '代码 Apache-2.0 · 文档 CC BY-SA 4.0',
                  child: Text(
                    'TSIG 是独立开源项目，与奎享科技（Kvenjoy）及 KDraw 无隶属关系。示例 APK 仅用于兼容性研究，不随应用发布。',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.6),
                  ),
                ),
                TsigSpace.vLg,
                TsigListCard(
                  children: [
                    for (final i in items)
                      ListTile(
                        leading: const Icon(Icons.verified_outlined),
                        title: Text(i.$1, style: Theme.of(context).textTheme.titleSmallEmphasized),
                        subtitle: Text(i.$2, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
