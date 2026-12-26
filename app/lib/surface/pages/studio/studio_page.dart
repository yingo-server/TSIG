/// TSIG Studio — MD3E composition workspace.
library;

import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controller/workspace_controller.dart';
import '../../types.dart';
import '../toolbox/tool_registry.dart';
import '../../view/catalogs/paper_catalog.dart';
import '../../view/catalogs/template_catalog.dart';
import '../../controller/feedback.dart';
import '../../view/foundation/tsig_buttons.dart';
import '../../view/foundation/tsig_surface.dart';
import '../../view/inputs/tsig_inputs.dart';
import '../../view/tokens/tsig_tokens.dart';
import '../../view/tokens/tsig_tones.dart';
import '../machine/machine_page.dart';
import '../../view/domain/page_preview.dart';

class StudioPage extends StatefulWidget {
  const StudioPage({super.key});

  @override
  State<StudioPage> createState() => _StudioPageState();
}

class _StudioPageState extends State<StudioPage> {
  final TextEditingController _textCtrl = TextEditingController();
  bool _textInit = false;
  int _pageIndex = 0;
  bool _showGrid = true;
  bool _showTravel = true;
  bool _showMargins = true;
  int _inspectorTab = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_textInit) {
      _textCtrl.text = context.read<WorkspaceController>().text;
      _textInit = true;
    }
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _importFont() async {
    final state = context.read<WorkspaceController>();
    try {
      final file = await openFile(
        acceptedTypeGroups: const [XTypeGroup(label: 'gfont / tfont 字库', extensions: ['gfont', 'tfont'])],
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final ok = await state.importFont(file.name, bytes);
      if (!mounted) return;
      if (ok) {
        showTsigSuccess(context, '已导入字库 ${file.name}');
      } else {
        showTsigError(context, state.lastError ?? '导入失败');
      }
    } catch (e) {
      if (!mounted) return;
      showTsigError(context, '导入失败：$e');
    }
  }

  void _startJob(BuildContext context, WorkspaceController state) {
    if (!state.device.isReady) {
      showTsigSnack(
        context,
        '设备未就绪：先到机器页连接，或使用 Mock 模拟器。',
        tone: TsigTone.warning,
        actionLabel: '打开机器页',
        onAction: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MachinePage())),
      );
      return;
    }
    final ok = state.startJob();
    if (ok) {
      showTsigSuccess(context, '作业已开始：${state.device.jobTotal} 行');
    } else {
      showTsigError(context, state.lastError ?? '无法开始作业');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    if (_textCtrl.text != state.text) {
      _textCtrl.text = state.text;
    }
    final window = TsigBreakpoints.of(MediaQuery.sizeOf(context).width);
    final wide = window == TsigWindowSize.expanded || window == TsigWindowSize.large || window == TsigWindowSize.extraLarge;
    final layout = state.layout;
    if (layout != null && _pageIndex >= layout.pages.length) _pageIndex = 0;
  return SingleChildScrollView(
      padding: TsigInsets.page(window),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: TsigSizes.contentMax),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(context, state),
              TsigSpace.vLg,
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: _previewColumn(context, state)),
                    TsigSpace.hLg,
                    SizedBox(width: TsigSizes.inspector, child: _inspector(context, state)),
                  ],
                )
              else ...[
                _previewColumn(context, state),
                TsigSpace.vLg,
                _inspector(context, state),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, WorkspaceController state) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: TsigShapes.rMd),
          alignment: Alignment.center,
          child: Icon(Icons.brush_outlined, size: 20, color: scheme.onPrimaryContainer),
        ),
        TsigSpace.hMd,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('创作台', maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleLargeEmphasized),
              TsigSpace.vXxs,
              Text(
                '${state.selectedFont?.displayName ?? '未选择字体'} · ${state.text.runes.length} 字符 · ${state.layout?.pages.length ?? 0} 页',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        TsigSpace.hSm,
        IconButton.outlined(
          tooltip: '导入字库',
          onPressed: _importFont,
          icon: const Icon(Icons.file_open_outlined, size: 18),
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints.tightFor(width: 40, height: 40),
          padding: EdgeInsets.zero,
        ),
        TsigSpace.hSm,
        FilledButton.icon(
          onPressed: () => _startJob(context, state),
          icon: const Icon(Icons.play_arrow, size: 18),
          label: const Text('书写'),
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: TsigSpace.md),
            visualDensity: VisualDensity.compact,
          ),
        ),
      ],
    );
  }

  Widget _previewColumn(BuildContext context, WorkspaceController state) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final layout = state.layout;
    final path = state.toolpath;
    final pages = layout?.pages.length ?? 0;
    final idx = pages == 0 ? 0 : _pageIndex.clamp(0, pages - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TsigTextField(
          label: '书写内容',
          hint: '输入文字',
          controller: _textCtrl,
          maxLines: 4,
          minLines: 2,
          keyboardType: TextInputType.multiline,
          suffix: _textCtrl.text.isEmpty ? null : IconButton(tooltip: '清空', onPressed: () {
            _textCtrl.clear();
            context.read<WorkspaceController>().setText('');
          }, icon: const Icon(Icons.close)),
          onChanged: (v) => context.read<WorkspaceController>().setText(v),
        ),
        TsigSpace.vSm,
        SizedBox(
          height: 34,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: TsigSpace.sm),
                child: Center(
                  child: Text('快捷文案', style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
                ),
              ),
              for (final t in kTsigTemplates.take(8))
                Padding(
                  padding: const EdgeInsets.only(right: TsigSpace.xs),
                  child: ActionChip(
                    label: Text(t.name.split('·').first.trim(), maxLines: 1, style: theme.textTheme.labelMedium),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                    onPressed: () {
                      _textCtrl.text = t.text;
                      context.read<WorkspaceController>().setText(t.text);
                    },
                  ),
                ),
            ],
          ),
        ),
        TsigSpace.vMd,
        TsigCard(
          padding: const EdgeInsets.all(TsigSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.preview_outlined, size: TsigSizes.iconSm, color: scheme.onSurfaceVariant),
                  TsigSpace.hSm,
                  Text('页面预览', style: theme.textTheme.titleSmallEmphasized),
                  const Spacer(),
                  if (pages > 1) ...[
                    IconButton(tooltip: '上一页', onPressed: idx > 0 ? () => setState(() => _pageIndex = idx - 1) : null, icon: const Icon(Icons.chevron_left)),
                    Text('${idx + 1} / $pages', style: theme.textTheme.labelMedium),
                    IconButton(tooltip: '下一页', onPressed: idx < pages - 1 ? () => setState(() => _pageIndex = idx + 1) : null, icon: const Icon(Icons.chevron_right)),
                  ] else
                    TsigPill('1 页', tone: TsigTone.neutral),
                ],
              ),
              TsigSpace.vSm,
              Wrap(
                spacing: TsigSpace.sm,
                runSpacing: TsigSpace.sm,
                children: [
                  FilterChip(label: const Text('网格'), selected: _showGrid, onSelected: (v) => setState(() => _showGrid = v)),
                  FilterChip(label: const Text('空走'), selected: _showTravel, onSelected: (v) => setState(() => _showTravel = v)),
                  FilterChip(label: const Text('边距'), selected: _showMargins, onSelected: (v) => setState(() => _showMargins = v)),
                ],
              ),
              TsigSpace.vMd,
              if (layout == null || layout.glyphCount == 0)
                const TsigEmptyState(
                  compact: true,
                  icon: Icons.brush_outlined,
                  title: '暂无内容',
                  body: '输入文字',
                )
              else
                InteractiveViewer(
                  minScale: 0.6,
                  maxScale: 3,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 380),
                    child: PagePreview(
                      result: layout,
                      pageIndex: idx,
                      showGrid: _showGrid,
                      showTravel: _showTravel,
                      showMargins: _showMargins,
                    ),
                  ),
                ),
              TsigSpace.vMd,
              Wrap(
                spacing: TsigSpace.sm,
                runSpacing: TsigSpace.sm,
                children: [
                  TsigPill('字形 ${layout?.glyphCount ?? 0}', tone: TsigTone.primary),
                  if (path != null) ...[
                    TsigPill('走笔 ${path.drawLengthMm.toStringAsFixed(0)} mm', tone: TsigTone.tertiary),
                    TsigPill('空走 ${path.travelLengthMm.toStringAsFixed(0)} mm', tone: TsigTone.secondary),
                    TsigPill('用时 ${path.estimateSeconds(state.profile).toStringAsFixed(0)} s', tone: TsigTone.primary),
                  ],
                  if ((layout?.missing.length ?? 0) > 0) TsigPill('缺字 ${layout!.missing.length}', tone: TsigTone.danger),
                ],
              ),
            ],
          ),
        ),
        if ((layout?.missing.isNotEmpty ?? false)) ...[
          TsigSpace.vMd,
          TsigBanner(
            tone: TsigTone.warning,
            title: '缺少字符',
            message: layout!.missing.take(30).map(String.fromCharCode).join(' ') + (layout.missing.length > 30 ? ' …' : ''),
            action: TextButton(onPressed: () => showTsigMessageDialog(context, title: '缺字处理', content: const Text('到字库工坊导入补字库，或在创作台切换其他字体。')), child: const Text('处理')),
          ),
        ],
      ],
    );
  }

  Widget _inspector(BuildContext context, WorkspaceController state) {
    final tabs = const ['字体', '排版', '页面', '输出'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TsigSegmentedField<int>(
          options: [
            for (var i = 0; i < tabs.length; i++) (i, tabs[i], null),
          ],
          selected: _inspectorTab,
          onChanged: (v) => setState(() => _inspectorTab = v),
          expanded: true,
        ),
        TsigSpace.vMd,
        if (_inspectorTab == 0) _fontPanel(context, state),
        if (_inspectorTab == 1) _typePanel(context, state),
        if (_inspectorTab == 2) _pagePanel(context, state),
        if (_inspectorTab == 3) _outputPanel(context, state),
      ],
    );
  }

  Widget _fontPanel(BuildContext context, WorkspaceController state) {
    final selected = state.selectedFont;
    return Column(
      children: [
        TsigSectionCard(
          title: '字体',
          trailing: TsigIconAction(icon: Icons.file_open_outlined, tooltip: '导入字库', onPressed: _importFont, size: TsigButtonSize.small),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.fonts.isEmpty)
                const TsigEmptyState(compact: true, icon: Icons.font_download_outlined, title: '还没有字库', body: '导入 .gfont 或 .tfont 字库文件。')
              else ...[
                TsigDropdownField<int>(
                  label: '当前字库',
                  value: state.selectedFontIndex.clamp(0, state.fonts.length - 1),
                  items: List.generate(state.fonts.length, (i) => i),
                  labelOf: (i) => '${state.fonts[i].displayName} · ${state.fonts[i].font.length} 字',
                  onChanged: (i) => context.read<WorkspaceController>().selectFont(i),
                ),
                TsigSpace.vMd,
                if (selected != null) ...[
                  TsigKeyValueList(
                    labelWidth: 80,
                    items: [
                      ('文件', selected.fileName),
                      ('格式', selected.format.toUpperCase()),
                      ('版本', 'v${selected.font.meta.version} · ${selected.font.meta.container}'),
                      ('作者', selected.font.meta.author.isEmpty ? '—' : selected.font.meta.author),
                      ('类型', selected.font.meta.typeName),
                      ('边界', '${selected.font.meta.boundary}'),
                    ],
                  ),
                  TsigSpace.vMd,
                  Wrap(
                    spacing: TsigSpace.sm,
                    runSpacing: TsigSpace.sm,
                    children: [
                      TsigPill('字形 ${selected.font.length}', tone: TsigTone.primary),
                      TsigPill('警告 ${selected.font.warnings.length}', tone: selected.font.warnings.isEmpty ? TsigTone.neutral : TsigTone.warning),
                    ],
                  ),
                ],
              ],
            ],
          ),
        ),
        TsigSpace.vMd,
        TsigToolIntro(
          text: '排版引擎会按字体加载顺序自动补位：主字体缺字时，依次尝试已加载的其他字库，并把缺失字符记录在缺字表中。',
          chips: [('多字体回退', TsigTone.primary)],
        ),
      ],
    );
  }

  Widget _typePanel(BuildContext context, WorkspaceController state) {
    final spec = state.textSpec;
    return TsigSectionCard(
      title: '排版',
      subtitle: '字号、行距、字距、对齐与手写抖动',
      child: Column(
        children: [
          TsigSliderField(
            label: '字号',
            value: spec.fontSizeMm.clamp(4, 60).toDouble(),
            min: 4,
            max: 60,
            divisions: 112,
            format: (v) => '${v.toStringAsFixed(1)} mm',
            onChanged: (v) => context.read<WorkspaceController>().setTextSpec(spec.copyWith(fontSizeMm: v)),
          ),
          TsigSliderField(
            label: '行距',
            value: spec.lineSpacingMm.clamp(0, 30).toDouble(),
            min: 0,
            max: 30,
            divisions: 60,
            format: (v) => '${v.toStringAsFixed(1)} mm',
            onChanged: (v) => context.read<WorkspaceController>().setTextSpec(spec.copyWith(lineSpacingMm: v)),
          ),
          TsigSliderField(
            label: '字距',
            value: spec.letterSpacingMm.clamp(-4, 20).toDouble(),
            min: -4,
            max: 20,
            divisions: 48,
            format: (v) => '${v.toStringAsFixed(1)} mm',
            onChanged: (v) => context.read<WorkspaceController>().setTextSpec(spec.copyWith(letterSpacingMm: v)),
          ),
          TsigSpace.vSm,
          TsigSegmentedField<TextAlignH>(
            options: const [
              (TextAlignH.left, '左对齐', Icons.format_align_left),
              (TextAlignH.center, '居中', Icons.format_align_center),
              (TextAlignH.right, '右对齐', Icons.format_align_right),
            ],
            selected: spec.align,
            onChanged: (v) => context.read<WorkspaceController>().setTextSpec(spec.copyWith(align: v)),
            expanded: true,
          ),
          TsigSpace.vMd,
          TsigSliderField(
            label: '手写抖动',
            value: spec.jitterMm.clamp(0, 3).toDouble(),
            min: 0,
            max: 3,
            divisions: 60,
            format: (v) => '${v.toStringAsFixed(2)} mm',
            onChanged: (v) => context.read<WorkspaceController>().setTextSpec(spec.copyWith(jitterMm: v)),
          ),
          TsigSliderField(
            label: '角度抖动',
            value: spec.jitterRotationDeg.clamp(0, 8).toDouble(),
            min: 0,
            max: 8,
            divisions: 32,
            format: (v) => '${v.toStringAsFixed(1)}°',
            onChanged: (v) => context.read<WorkspaceController>().setTextSpec(spec.copyWith(jitterRotationDeg: v)),
          ),
          TsigSliderField(
            label: '水平拉伸',
            value: spec.glyphScaleX.clamp(0.5, 1.5).toDouble(),
            min: 0.5,
            max: 1.5,
            divisions: 100,
            format: (v) => '${(v * 100).toStringAsFixed(0)}%',
            onChanged: (v) => context.read<WorkspaceController>().setTextSpec(spec.copyWith(glyphScaleX: v)),
          ),
          TsigSliderField(
            label: '垂直拉伸',
            value: spec.glyphScaleY.clamp(0.5, 1.5).toDouble(),
            min: 0.5,
            max: 1.5,
            divisions: 100,
            format: (v) => '${(v * 100).toStringAsFixed(0)}%',
            onChanged: (v) => context.read<WorkspaceController>().setTextSpec(spec.copyWith(glyphScaleY: v)),
          ),
        ],
      ),
    );
  }

  Widget _pagePanel(BuildContext context, WorkspaceController state) {
    final page = state.page;
    final commonPapers = kTsigPapers.where((p) => const ['p014', 'p018', 'p024', 'p030', 'p032', 'p033', 'p034', 'p035', 'p040', 'p050', 'p060', 'p068'].contains(p.id)).toList();
    return Column(
      children: [
        TsigSectionCard(
          title: '页面',
          subtitle: '${page.widthMm.toStringAsFixed(0)} × ${page.heightMm.toStringAsFixed(0)} mm',
          child: Column(
            children: [
              TsigDropdownField<String>(
                label: '快速纸张',
                value: commonPapers.any((p) => (p.widthMm - page.widthMm).abs() < 0.51 && (p.heightMm - page.heightMm).abs() < 0.51) ? commonPapers.firstWhere((p) => (p.widthMm - page.widthMm).abs() < 0.51 && (p.heightMm - page.heightMm).abs() < 0.51).id : 'custom',
                items: ['custom', for (final p in commonPapers) p.id],
                labelOf: (id) => id == 'custom' ? '自定义 / 当前' : '${commonPapers.firstWhere((p) => p.id == id).name} · ${commonPapers.firstWhere((p) => p.id == id).sizeLabel}',
                onChanged: (id) {
                  if (id == 'custom') return;
                  final p = commonPapers.firstWhere((p) => p.id == id);
                  context.read<WorkspaceController>().setPage(page.copyWith(widthMm: p.widthMm, heightMm: p.heightMm));
                },
              ),
              TsigSpace.vMd,
              Row(
                children: [
                  Expanded(child: TsigNumberField(label: '宽 mm', value: page.widthMm, min: 10, max: 1000, onChanged: (v) => context.read<WorkspaceController>().setPage(page.copyWith(widthMm: v)))),
                  TsigSpace.hSm,
                  Expanded(child: TsigNumberField(label: '高 mm', value: page.heightMm, min: 10, max: 1500, onChanged: (v) => context.read<WorkspaceController>().setPage(page.copyWith(heightMm: v)))),
                ],
              ),
              TsigSpace.vMd,
              TsigSegmentedField<int>(
                options: const [(1, '1 栏', null), (2, '2 栏', null), (3, '3 栏', null)],
                selected: page.columns.clamp(1, 3),
                onChanged: (v) => context.read<WorkspaceController>().setPage(page.copyWith(columns: v)),
                expanded: true,
              ),
              TsigSpace.vMd,
              TsigSliderField(
                label: '页边距',
                value: page.marginLeft.clamp(0, 80).toDouble(),
                min: 0,
                max: 80,
                divisions: 80,
                format: (v) => '${v.toStringAsFixed(0)} mm',
                onChanged: (v) => context.read<WorkspaceController>().setPage(page.copyWith(marginLeft: v, marginRight: v, marginTop: v, marginBottom: v)),
              ),
              TsigSwitchField(
                title: '启用格子',
                subtitle: page.hasGrid ? '${page.gridCols} 列 × ${page.gridRows} 行' : '关闭时按普通文本流排版',
                value: page.hasGrid,
                onChanged: (v) => context.read<WorkspaceController>().setPage(page.copyWith(gridCols: v ? 10 : 0, gridRows: v ? 8 : 0)),
              ),
              if (page.hasGrid) ...[
                TsigDropdownField<int>(
                  label: '格子列数',
                  value: [8, 10, 12, 16].contains(page.gridCols) ? page.gridCols : 10,
                  items: const [8, 10, 12, 16],
                  labelOf: (v) => '$v 列',
                  onChanged: (v) => context.read<WorkspaceController>().setPage(page.copyWith(gridCols: v)),
                ),
                TsigSpace.vSm,
                TsigDropdownField<int>(
                  label: '格子行数',
                  value: [6, 8, 10, 12, 16].contains(page.gridRows) ? page.gridRows : 8,
                  items: const [6, 8, 10, 12, 16],
                  labelOf: (v) => '$v 行',
                  onChanged: (v) => context.read<WorkspaceController>().setPage(page.copyWith(gridRows: v)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _outputPanel(BuildContext context, WorkspaceController state) {
    final path = state.toolpath;
    return Column(
      children: [
        TsigSectionCard(
          title: '路径',
          subtitle: '笔画顺序与作业输出',
          child: Column(
            children: [
              TsigSwitchField(
                title: '优化笔画顺序',
                subtitle: '最近邻排序，可减少空走但会改变笔顺',
                value: state.optimizeOrder,
                onChanged: (v) => context.read<WorkspaceController>().setOptimizeOrder(v),
              ),
              TsigSpace.vMd,
              if (path != null) ...[
                TsigProgressRow(
                  label: '走笔 / 空走',
                  value: path.drawLengthMm + path.travelLengthMm <= 0 ? 0 : path.drawLengthMm / (path.drawLengthMm + path.travelLengthMm),
                  trailing: '${path.drawLengthMm.toStringAsFixed(0)} / ${path.travelLengthMm.toStringAsFixed(0)} mm',
                ),
                TsigSpace.vMd,
              ],
              TsigToolIntro(
                text: '目标：${state.profile.endpoint} · ${state.profile.firmware.title} · ${state.profile.transport.title}',
                chips: [
                  ('${state.profile.drawFeed.toStringAsFixed(0)} mm/min', TsigTone.primary),
                  ('${state.profile.jogFeed.toStringAsFixed(0)} mm/min 空走', TsigTone.secondary),
                  (state.device.phaseLabel, state.device.isReady ? TsigTone.tertiary : TsigTone.neutral),
                ],
              ),
              TsigSpace.vMd,
              TsigFilledButton(
                label: state.device.isReady ? '开始书写' : '连接到机器后开始书写',
                icon: Icons.play_arrow,
                expanded: true,
                onPressed: () => _startJob(context, state),
              ),
              TsigSpace.vSm,
              TsigOutlinedButton(
                label: '打开机器控制',
                icon: Icons.print_outlined,
                expanded: true,
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MachinePage())),
              ),
            ],
          ),
        ),
        TsigSpace.vMd,
        TsigSectionCard(
          title: '当前参数摘要',
          child: TsigKeyValueList(
            labelWidth: 92,
            items: [
              ('字号', '${state.textSpec.fontSizeMm.toStringAsFixed(1)} mm'),
              ('行距', '${state.textSpec.lineSpacingMm.toStringAsFixed(1)} mm'),
              ('字距', '${state.textSpec.letterSpacingMm.toStringAsFixed(1)} mm'),
              ('对齐', state.textSpec.align == TextAlignH.center ? '居中' : state.textSpec.align == TextAlignH.right ? '右对齐' : '左对齐'),
              ('抖动', '${state.textSpec.jitterMm.toStringAsFixed(2)} mm / ${state.textSpec.jitterRotationDeg.toStringAsFixed(1)}°'),
              ('页面', '${state.page.widthMm.toStringAsFixed(0)} × ${state.page.heightMm.toStringAsFixed(0)} mm'),
            ],
          ),
        ),
      ],
    );
  }
}
