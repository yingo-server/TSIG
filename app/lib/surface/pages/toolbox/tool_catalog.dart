/// TSIG toolbox catalog (MD3E).
library;

import 'package:material_ui/material_ui.dart';

import '../../view/tokens/tsig_tones.dart';
import 'tool_registry.dart';
import 'tools/extra_tools.dart';
import 'tools/font_tools.dart';
import 'tools/gcode_tools.dart';
import 'tools/paper_tool.dart';
import 'tools/system_tools.dart';
import 'tools/template_tool.dart';
import 'tools/text_stats_tool.dart';
import 'tools/generated_tools.dart';
import 'tools/knowledge_tools.dart';
import 'tools/generated_tools2.dart';
import 'tools/generated_tools3.dart';
import 'tools/generated_tools4.dart';
import 'tools/generated_tools5.dart';
import '../projects/projects_page.dart';
import '../guides/guides.dart';
import '../settings/settings_page.dart';
import '../machine/diagnostics_page.dart';
import '../fontlab/font_specimen_page.dart';

const List<String> kToolCategories = [
  '全部',
  '排版与纸张',
  '字库与字体',
  'G-code',
  '机器与固件',
  '创作模板',
  '参考与帮助',
  'MD3E',
  '计算工具',
  '参考速查',
  '清单工具',
];

List<TsigToolEntry> buildTsigTools() {
  return [
    // 排版与纸张
    TsigToolEntry(
      id: 'paper',
      title: '纸张规格库',
      subtitle: '93 种纸张 / 开本 / 信封 / 书法 / 标签',
      category: '排版与纸张',
      icon: Icons.straighten,
      tone: TsigTone.primary,
      keywords: ['纸', '尺寸', 'A4', '春联', '福字', '奖状', '明信片', '信封'],
      builder: _paper,
    ),
    TsigToolEntry(
      id: 'templates',
      title: '模板与文案',
      subtitle: '53 个书法 / 信札 / 请柬 / 奖状模板',
      category: '创作模板',
      icon: Icons.dashboard_customize_outlined,
      tone: TsigTone.tertiary,
      keywords: ['模板', '春联', '信', '奖状', '请柬', '文案'],
      builder: _templates,
    ),
    TsigToolEntry(
      id: 'text-stats',
      title: '文本统计',
      subtitle: '字符、行数、唯一字符与缺字覆盖',
      category: '排版与纸张',
      icon: Icons.text_fields,
      tone: TsigTone.secondary,
      keywords: ['字数', '统计', '去重', '缺字', '字符'],
      builder: _textStats,
    ),
    TsigToolEntry(
      id: 'char-freq',
      title: '字符频率',
      subtitle: '高频字符柱状图',
      category: '排版与纸张',
      icon: Icons.bar_chart,
      tone: TsigTone.secondary,
      keywords: ['频率', '统计', '重复'],
      builder: _charFreq,
    ),
    // 字库与字体
    TsigToolEntry(
      id: 'font-health',
      title: '字库体检',
      subtitle: '覆盖、空字形、贝塞尔与解析警告',
      category: '字库与字体',
      icon: Icons.monitor_heart_outlined,
      tone: TsigTone.tertiary,
      keywords: ['字库', '字体', '体检', '缺字', '覆盖'],
      builder: _fontHealth,
    ),
    TsigToolEntry(
      id: 'glyph-gallery',
      title: '字形画廊',
      subtitle: '浏览全部字形，按字符或码点搜索',
      category: '字库与字体',
      icon: Icons.grid_view_outlined,
      tone: TsigTone.primary,
      keywords: ['字形', '画廊', 'glyph', '字体'],
      builder: _glyphGallery,
    ),
    TsigToolEntry(
      id: 'font-compare',
      title: '字体对比',
      subtitle: '同一段文字对比所有已加载字体',
      category: '字库与字体',
      icon: Icons.compare_arrows,
      tone: TsigTone.secondary,
      keywords: ['对比', '字体', '混排'],
      builder: _fontCompare,
    ),
    // G-code
    TsigToolEntry(
      id: 'gcode-analyzer',
      title: 'G-code 分析器',
      subtitle: '行数、移动、空走、距离与时间',
      category: 'G-code',
      icon: Icons.analytics_outlined,
      tone: TsigTone.primary,
      keywords: ['G-code', 'Gcode', '分析', '路径', '时间', 'GRBL'],
      builder: _gcodeAnalyzer,
    ),
    TsigToolEntry(
      id: 'gcode-viewer',
      title: '轨迹模拟器',
      subtitle: '把 G-code 画成空走 / 走笔轨迹',
      category: 'G-code',
      icon: Icons.timeline,
      tone: TsigTone.secondary,
      keywords: ['G-code', '模拟', '预览', '轨迹', 'GRBL'],
      builder: _gcodeViewer,
    ),
    TsigToolEntry(
      id: 'time-estimator',
      title: '时间估算器',
      subtitle: '走笔、空走、延时与固定开销',
      category: 'G-code',
      icon: Icons.timer_outlined,
      tone: TsigTone.tertiary,
      keywords: ['时间', '估算', '速度', '进给'],
      builder: _timeEstimator,
    ),
    TsigToolEntry(
      id: 'stroke-optimizer',
      title: '笔画排序优化',
      subtitle: '对比最近邻排序前后的空走距离',
      category: 'G-code',
      icon: Icons.auto_fix_high_outlined,
      tone: TsigTone.secondary,
      keywords: ['笔画', '排序', '优化', '空走', '最近邻'],
      builder: _strokeOptimizer,
    ),
    TsigToolEntry(
      id: 'gcode-chunker',
      title: '作业分块',
      subtitle: '按字节预算切分 G-code 块',
      category: 'G-code',
      icon: Icons.view_module_outlined,
      tone: TsigTone.primary,
      keywords: ['分块', 'chunk', '上传', '流式'],
      builder: _gcodeChunker,
    ),
    TsigToolEntry(
      id: 'gcode-line',
      title: 'G-code 单行检查',
      subtitle: '把一行 G-code 拆成字词解释',
      category: 'G-code',
      icon: Icons.short_text,
      tone: TsigTone.secondary,
      keywords: ['G-code', '解析', '单行', '字词'],
      builder: _gcodeLine,
    ),
    TsigToolEntry(
      id: 'gcode-quickref',
      title: 'G-code 速查',
      subtitle: '常用 G / M 指令表',
      category: 'G-code',
      icon: Icons.menu_book_outlined,
      tone: TsigTone.neutral,
      keywords: ['G-code', '速查', '指令', '手册'],
      builder: _gcodeQuickRef,
    ),
    TsigToolEntry(
      id: 'tsig-off',
      title: 'TSIG-OFF 帧预览',
      subtitle: '16 字节头 + CRC32 + 载荷',
      category: 'G-code',
      icon: Icons.memory,
      tone: TsigTone.tertiary,
      keywords: ['TSIG-OFF', '帧', 'CRC32', '协议'],
      builder: _tsigOff,
    ),
    TsigToolEntry(
      id: 'job-summary',
      title: '作业摘要',
      subtitle: '编译后的行数、字节与预计时间',
      category: '机器与固件',
      icon: Icons.receipt_long_outlined,
      tone: TsigTone.secondary,
      keywords: ['作业', '摘要', '行数', '字节'],
      builder: _jobSummary,
    ),
    // 机器与固件
    TsigToolEntry(
      id: 'unit',
      title: '单位换算',
      subtitle: 'mm / inch / pt / 进给 / 步进 / 串口',
      category: '机器与固件',
      icon: Icons.calculate_outlined,
      tone: TsigTone.primary,
      keywords: ['单位', '换算', '毫米', '英寸', '点', 'pt', 'inch'],
      builder: _unit,
    ),
    TsigToolEntry(
      id: 'coordinate',
      title: '坐标与轴变换',
      subtitle: '翻转 X/Y、交换 XY、偏移',
      category: '机器与固件',
      icon: Icons.transform,
      tone: TsigTone.secondary,
      keywords: ['坐标', '翻转', '镜像', '交换', '偏移', '轴'],
      builder: _coordinate,
    ),
    TsigToolEntry(
      id: 'firmware',
      title: '固件兼容矩阵',
      subtitle: 'GRBL / Marlin / K_AT / EBB 能力对照',
      category: '机器与固件',
      icon: Icons.grid_on,
      tone: TsigTone.tertiary,
      keywords: ['固件', 'GRBL', 'Marlin', 'K_AT', 'EBB', '兼容'],
      builder: _firmware,
    ),
    TsigToolEntry(
      id: 'pen-preset',
      title: '笔控预设',
      subtitle: '舵机 / 激光 / 步进 / 风扇 / EBB',
      category: '机器与固件',
      icon: Icons.draw_outlined,
      tone: TsigTone.primary,
      keywords: ['笔控', '舵机', '激光', '步进', '预设'],
      builder: _penPreset,
    ),
    TsigToolEntry(
      id: 'calibration',
      title: '轴校准',
      subtitle: '100 mm 实测换算 steps/mm',
      category: '机器与固件',
      icon: Icons.tune,
      tone: TsigTone.tertiary,
      keywords: ['校准', 'steps', '步进', '轴'],
      builder: _calibration,
    ),
    // 参考与帮助
    TsigToolEntry(
      id: 'shortcuts',
      title: '快捷键',
      subtitle: '桌面端键盘操作速查',
      category: '参考与帮助',
      icon: Icons.keyboard_outlined,
      tone: TsigTone.primary,
      keywords: ['快捷键', '键盘', 'Ctrl', 'Cmd'],
      builder: _shortcuts,
    ),
    TsigToolEntry(
      id: 'faq',
      title: '常见问题',
      subtitle: '40 条协议、机器、字库问答',
      category: '参考与帮助',
      icon: Icons.help_outline,
      tone: TsigTone.secondary,
      keywords: ['FAQ', '问题', '帮助'],
      builder: _faq,
    ),
    TsigToolEntry(
      id: 'about',
      title: '关于与协议',
      subtitle: '版本、可信度分级与文档索引',
      category: '参考与帮助',
      icon: Icons.info_outline,
      tone: TsigTone.neutral,
      keywords: ['关于', '版本', '协议', '白皮书', 'TSIG'],
      builder: _about,
    ),
    // MD3E
    TsigToolEntry(
      id: 'component-gallery',
      title: 'MD3E 组件画廊',
      subtitle: '全部 Material 3 Expressive 组件与变体',
      category: 'MD3E',
      icon: Icons.widgets_outlined,
      tone: TsigTone.primary,
      keywords: ['MD3E', '组件', '画廊', '设计系统'],
      builder: _gallery,
    ),
    TsigToolEntry(
      id: 'theme-roles',
      title: 'MD3E 色彩角色',
      subtitle: '当前 ColorScheme 的全部角色',
      category: 'MD3E',
      icon: Icons.palette_outlined,
      tone: TsigTone.tertiary,
      keywords: ['MD3E', '颜色', 'ColorScheme', '主题'],
      builder: _themeRoles,
    ),
    TsigToolEntry(
      id: 'typography',
      title: 'MD3E 字阶',
      subtitle: 'material2025 15 级字阶 + 强调变体',
      category: 'MD3E',
      icon: Icons.text_format,
      tone: TsigTone.secondary,
      keywords: ['MD3E', '字体', '字阶', 'Typography'],
      builder: _typography,
    ),
    TsigToolEntry(
      id: 'motion-lab',
      title: 'MD3E 动效实验室',
      subtitle: 'Springs.expressive*、LoadingIndicator',
      category: 'MD3E',
      icon: Icons.animation,
      tone: TsigTone.tertiary,
      keywords: ['MD3E', '动效', '弹簧', 'LoadingIndicator'],
      builder: _motionLab,
    ),
    ...buildGeneratedTools(),
    ...buildKnowledgeTools(),
    ...buildGeneratedTools2(),
    ...buildGeneratedTools3(),
    ...buildGeneratedTools4(),
    ...buildGeneratedTools5(),
    TsigToolEntry(id: 'font-specimen', title: '字体样张', subtitle: '单字放大、短句样张与结构统计', category: '字库与字体', icon: Icons.article_outlined, tone: TsigTone.secondary, keywords: const ['样张', '字体', '单字', '结构'], builder: _specimen),
    TsigToolEntry(id: 'diagnostics', title: '机器诊断', subtitle: '自检项、吞吐、建议与诊断报告', category: '机器与固件', icon: Icons.monitor_heart_outlined, tone: TsigTone.tertiary, keywords: const ['诊断', '自检', '健康', '吞吐', 'RTT'], builder: _diagnostics),
    TsigToolEntry(id: 'projects', title: '作品工程', subtitle: '保存、载入与复制本地作品工程', category: '创作模板', icon: Icons.folder_copy_outlined, tone: TsigTone.primary, keywords: const ['工程', '项目', '保存', '工程文件'], builder: _projects),
    TsigToolEntry(id: 'protocol-doc', title: '通信协议白皮书', subtitle: '七层模型、方言、流控与 TSIG-OFF', category: '参考与帮助', icon: Icons.article_outlined, tone: TsigTone.primary, keywords: const ['白皮书', '协议', 'TSIG-OFF', 'GRBL'], builder: _protocolDoc),
    TsigToolEntry(id: 'gfont-doc', title: 'gfont 格式规范', subtitle: 'v3–v8、TEA-CBC、ZIP 字形、enjoy、tfont', category: '参考与帮助', icon: Icons.font_download_outlined, tone: TsigTone.secondary, keywords: const ['gfont', '格式', '规范', 'TEA', 'tfont'], builder: _gfontDoc),
    TsigToolEntry(id: 'brand-guide', title: '品牌与 MD3E', subtitle: '点石成金 · 设计原则与图标体系', category: 'MD3E', icon: Icons.auto_awesome, tone: TsigTone.tertiary, keywords: const ['品牌', '点石成金', 'MD3E', '设计'], builder: _brand),
    TsigToolEntry(id: 'changelog', title: '更新记录', subtitle: 'v0.1.0 第一炉金', category: '参考与帮助', icon: Icons.list_alt_outlined, tone: TsigTone.tertiary, keywords: const ['更新', '版本', 'changelog'], builder: _changelog),
    TsigToolEntry(id: 'license', title: '许可与第三方组件', subtitle: 'Apache / CC / OFL / MIT / BSD', category: '参考与帮助', icon: Icons.verified_outlined, tone: TsigTone.neutral, keywords: const ['许可', '协议', '开源', '第三方'], builder: _license),
    TsigToolEntry(id: 'onboarding', title: '新手指引', subtitle: '四步了解点石成金', category: '参考与帮助', icon: Icons.explore_outlined, tone: TsigTone.primary, keywords: const ['新手', '引导', '介绍'], builder: _onboarding),
    TsigToolEntry(id: 'settings', title: '设置', subtitle: '外观、创作台、机器、协议与数据', category: '参考与帮助', icon: Icons.tune, tone: TsigTone.secondary, keywords: const ['设置', '偏好', '主题', '语言'], builder: _settings),

  ];
}

Widget _paper(BuildContext context) => const PaperToolPage();
Widget _templates(BuildContext context) => const TemplateToolPage();
Widget _textStats(BuildContext context) => const TextStatsToolPage();
Widget _charFreq(BuildContext context) => const CharacterFrequencyToolPage();
Widget _fontHealth(BuildContext context) => const FontHealthToolPage();
Widget _glyphGallery(BuildContext context) => const GlyphGalleryToolPage();
Widget _fontCompare(BuildContext context) => const FontCompareToolPage();
Widget _gcodeAnalyzer(BuildContext context) => const GcodeAnalyzerToolPage();
Widget _gcodeViewer(BuildContext context) => const GcodeViewerToolPage();
Widget _timeEstimator(BuildContext context) => const TimeEstimatorToolPage();
Widget _strokeOptimizer(BuildContext context) => const StrokeOptimizerToolPage();
Widget _gcodeChunker(BuildContext context) => const GcodeChunkerToolPage();
Widget _gcodeLine(BuildContext context) => const GcodeLineInspectorToolPage();
Widget _gcodeQuickRef(BuildContext context) => const GcodeQuickRefToolPage();
Widget _tsigOff(BuildContext context) => const TsigOffToolPage();
Widget _jobSummary(BuildContext context) => const JobSummaryToolPage();
Widget _unit(BuildContext context) => const UnitToolPage();
Widget _coordinate(BuildContext context) => const CoordinateToolPage();
Widget _firmware(BuildContext context) => const FirmwareToolPage();
Widget _penPreset(BuildContext context) => const PenPresetToolPage();
Widget _calibration(BuildContext context) => const CalibrationToolPage();
Widget _shortcuts(BuildContext context) => const ShortcutsToolPage();
Widget _faq(BuildContext context) => const FaqToolPage();
Widget _about(BuildContext context) => const AboutToolPage();
Widget _gallery(BuildContext context) => const ComponentGalleryToolPage();
Widget _themeRoles(BuildContext context) => const ThemeRolesToolPage();
Widget _typography(BuildContext context) => const TypographyToolPage();
Widget _motionLab(BuildContext context) => const MotionLabToolPage();

Widget _projects(BuildContext context) => const ProjectsPage();
Widget _protocolDoc(BuildContext context) => const ProtocolDocPage();
Widget _gfontDoc(BuildContext context) => const GfontDocPage();
Widget _brand(BuildContext context) => const BrandGuidePage();
Widget _changelog(BuildContext context) => const ChangelogPage();
Widget _license(BuildContext context) => const TsigLicensePage();
Widget _onboarding(BuildContext context) => const OnboardingPage();
Widget _settings(BuildContext context) => const SettingsPage();

Widget _diagnostics(BuildContext context) => const DiagnosticsPage();

Widget _specimen(BuildContext context) => const FontSpecimenPage();
