import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../core/app_state.dart';
import '../../core/layout/layout_engine.dart';
import '../../core/protocol/machine_models.dart';
import '../../widgets/tsig_widgets.dart';
import 'page_preview.dart';

class StudioPage extends StatefulWidget {
  const StudioPage({super.key});

  @override
  State<StudioPage> createState() => _StudioPageState();
}

class _StudioPageState extends State<StudioPage> {
  int _pageIndex = 0;
  final TextEditingController _textCtrl = TextEditingController();
  bool _textInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_textInit) {
      _textCtrl.text = context.read<AppState>().text;
      _textInit = true;
    }
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  static const _papers = <(String, double, double)>[
    ('A4 210×297', 210, 297),
    ('A5 148×210', 148, 210),
    ('B5 176×250', 176, 250),
    ('16K 185×260', 185, 260),
    ('信纸 140×210', 140, 210),
    ('明信片 148×100', 148, 100),
    ('奖状 297×210', 297, 210),
    ('春联 20×120', 20, 120),
    ('福字 40×40', 40, 40),
    ('自定义 当前', 0, 0),
  ];

  Future<void> _importFont() async {
    final state = context.read<AppState>();
    try {
      final file = await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(label: 'gfont / tfont 字库', extensions: ['gfont', 'tfont']),
        ],
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final ok = await state.importFont(file.name, bytes);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ok ? '已导入 ${file.name}' : (state.lastError ?? '导入失败'))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('导入失败：$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (_textCtrl.text != state.text) {
      _textCtrl.text = state.text;
    }
    final layout = state.layout;
    if (layout != null && _pageIndex >= layout.pages.length) {
      _pageIndex = 0;
    }
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 920;
      final preview = _buildPreview(context, state);
      final settings = _buildSettings(context, state);
      if (wide) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: preview)),
            Container(
              width: 390,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                border: Border(left: BorderSide(color: TsigColors.gold.withValues(alpha: 0.25))),
              ),
              child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: settings),
            ),
          ],
        );
      }
      return SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [preview, const SizedBox(height: 12), settings],
        ),
      );
    });
  }

  Widget _buildPreview(BuildContext context, AppState state) {
    final theme = Theme.of(context);
    final layout = state.layout;
    final path = state.toolpath;
    final pages = layout?.pages.length ?? 0;
    final idx = pages == 0 ? 0 : _pageIndex.clamp(0, pages - 1).toInt();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const TsigIcon(TsigIcons.studio, size: 20, color: TsigColors.gold),
            const SizedBox(width: 8),
            Text('创作台', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const Spacer(),
            if (pages > 1)
              Row(
                children: [
                  IconButton(
                    tooltip: '上一页',
                    onPressed: idx > 0 ? () => setState(() => _pageIndex = idx - 1) : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text('${idx + 1} / $pages'),
                  IconButton(
                    tooltip: '下一页',
                    onPressed: idx < pages - 1 ? () => setState(() => _pageIndex = idx + 1) : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _textCtrl,
          maxLines: 3,
          minLines: 2,
          style: theme.textTheme.bodyMedium,
          decoration: tsigInput('书写内容', hint: '输入要写的文字，支持换行'),
          onChanged: (v) {
            context.read<AppState>().setText(v);
          },
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 540, maxWidth: 720),
                child: PagePreview(result: layout ?? const LayoutResult(pages: [], missing: [], page: PageSpec()), pageIndex: idx),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusPill('页 ${pages == 0 ? 0 : idx + 1}/$pages', color: TsigColors.gold),
            StatusPill('字形 ${layout?.glyphCount ?? 0}', color: TsigColors.jade),
            if (path != null) ...[
              StatusPill('走笔 ${path.drawLengthMm.toStringAsFixed(0)} mm', color: TsigColors.jade),
              StatusPill('空走 ${path.travelLengthMm.toStringAsFixed(0)} mm', color: TsigColors.gold),
              StatusPill('约 ${path.estimateSeconds(state.profile).toStringAsFixed(0)} s', color: const Color(0xFF7FA6C9)),
            ],
            if ((layout?.missing.isNotEmpty ?? false))
              StatusPill('缺字 ${layout!.missing.length}', color: TsigColors.cinnabar),
          ],
        ),
        if (layout != null && layout.missing.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            '当前字库缺少：${layout.missing.take(24).map((e) => String.fromCharCode(e)).join(' ')}${layout.missing.length > 24 ? ' …' : ''}',
            style: theme.textTheme.bodySmall?.copyWith(color: TsigColors.cinnabar),
          ),
        ],
      ],
    );
  }

  Widget _buildSettings(BuildContext context, AppState state) {
    final fonts = state.fonts;
    final selIndex = fonts.isEmpty ? 0 : state.selectedFontIndex.clamp(0, fonts.length - 1).toInt();
    final page = state.page;
    final spec = state.textSpec;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          title: '字体',
          icon: TsigIcons.family,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (fonts.isNotEmpty)
                TsigDropdown<int>(
                  label: '当前字库',
                  value: selIndex,
                  items: List.generate(fonts.length, (i) => i),
                  labelOf: (i) => '${fonts[i].displayName} · ${fonts[i].format} · ${fonts[i].font.length} 字',
                  onChanged: (i) => context.read<AppState>().selectFont(i),
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _importFont,
                icon: const TsigIcon(TsigIcons.upload, size: 16),
                label: const Text('导入 .gfont / .tfont'),
              ),
            ],
          ),
        ),
        SectionCard(
          title: '排版',
          icon: TsigIcons.studio,
          child: Column(
            children: [
              LabeledSlider(
                label: '字号',
                value: spec.fontSizeMm,
                min: 4,
                max: 60,
                format: (v) => '${v.toStringAsFixed(1)} mm',
                onChanged: (v) => context.read<AppState>().setTextSpec(spec.copyWith(fontSizeMm: v)),
              ),
              LabeledSlider(
                label: '行距',
                value: spec.lineSpacingMm,
                min: 0,
                max: 30,
                format: (v) => '${v.toStringAsFixed(1)} mm',
                onChanged: (v) => context.read<AppState>().setTextSpec(spec.copyWith(lineSpacingMm: v)),
              ),
              LabeledSlider(
                label: '字距',
                value: spec.letterSpacingMm,
                min: -4,
                max: 20,
                format: (v) => '${v.toStringAsFixed(1)} mm',
                onChanged: (v) => context.read<AppState>().setTextSpec(spec.copyWith(letterSpacingMm: v)),
              ),
              TsigDropdown<TextAlignH>(
                label: '对齐',
                value: spec.align,
                items: TextAlignH.values,
                labelOf: (a) => switch (a) {
                  TextAlignH.left => '左对齐',
                  TextAlignH.center => '居中',
                  TextAlignH.right => '右对齐',
                },
                onChanged: (a) => context.read<AppState>().setTextSpec(spec.copyWith(align: a)),
              ),
              const SizedBox(height: 8),
              LabeledSlider(
                label: '手写抖动',
                value: spec.jitterMm,
                min: 0,
                max: 3,
                format: (v) => '${v.toStringAsFixed(2)} mm',
                onChanged: (v) => context.read<AppState>().setTextSpec(spec.copyWith(jitterMm: v)),
              ),
              LabeledSlider(
                label: '角度抖动',
                value: spec.jitterRotationDeg,
                min: 0,
                max: 8,
                format: (v) => '${v.toStringAsFixed(1)}°',
                onChanged: (v) => context.read<AppState>().setTextSpec(spec.copyWith(jitterRotationDeg: v)),
              ),
            ],
          ),
        ),
        SectionCard(
          title: '页面',
          icon: TsigIcons.mdiRuler,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TsigDropdown<int>(
                label: '纸张',
                value: _paperIndex(state),
                items: List.generate(_papers.length, (i) => i),
                labelOf: (i) => _papers[i].$1,
                onChanged: (i) {
                  final p = _papers[i];
                  if (p.$2 <= 0) return;
                  context.read<AppState>().setPage(page.copyWith(widthMm: p.$2, heightMm: p.$3));
                },
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TsigDropdown<int>(
                      label: '分栏',
                      value: page.columns.clamp(1, 3).toInt(),
                      items: const [1, 2, 3],
                      labelOf: (v) => '$v 栏',
                      onChanged: (v) => context.read<AppState>().setPage(page.copyWith(columns: v)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TsigDropdown<int>(
                      label: '格子列',
                      value: page.gridCols <= 0 ? 0 : page.gridCols,
                      items: const [0, 8, 10, 12, 14, 16],
                      labelOf: (v) => v == 0 ? '关闭格子' : '$v 列',
                      onChanged: (v) => context.read<AppState>().setPage(page.copyWith(gridCols: v, gridRows: v == 0 ? 0 : (page.gridRows > 0 ? page.gridRows : 8))),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TsigDropdown<int>(
                label: '格子行',
                value: page.gridRows <= 0 ? 0 : page.gridRows,
                items: const [0, 6, 8, 10, 12, 14, 16],
                labelOf: (v) => v == 0 ? '关闭格子' : '$v 行',
                onChanged: (v) => context.read<AppState>().setPage(page.copyWith(gridRows: v, gridCols: v == 0 ? 0 : (page.gridCols > 0 ? page.gridCols : 10))),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _NumberField(
                      label: '宽 mm',
                      value: page.widthMm,
                      onChanged: (v) => context.read<AppState>().setPage(page.copyWith(widthMm: v)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _NumberField(
                      label: '高 mm',
                      value: page.heightMm,
                      onChanged: (v) => context.read<AppState>().setPage(page.copyWith(heightMm: v)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LabeledSlider(
                label: '页边距',
                value: page.marginLeft,
                min: 0,
                max: 60,
                format: (v) => '${v.toStringAsFixed(0)} mm',
                onChanged: (v) => context.read<AppState>().setPage(page.copyWith(
                      marginLeft: v,
                      marginRight: v,
                      marginTop: v,
                      marginBottom: v,
                    )),
              ),
            ],
          ),
        ),
        SectionCard(
          title: '路径与输出',
          icon: TsigIcons.wand,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('优化笔画顺序（最近邻，会改变笔顺）'),
                value: state.optimizeOrder,
                onChanged: (v) => context.read<AppState>().setOptimizeOrder(v),
              ),
              const SizedBox(height: 4),
              FilledButton.icon(
                onPressed: () => _startJob(context, state),
                icon: const TsigIcon(TsigIcons.play, size: 16),
                label: const Text('开始书写', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 8),
              Text(
                '目标：${state.profile.endpoint} · ${state.profile.firmware.title}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  int _paperIndex(AppState state) {
    for (var i = 0; i < _papers.length - 1; i++) {
      final p = _papers[i];
      if ((p.$2 - state.page.widthMm).abs() < 0.51 && (p.$3 - state.page.heightMm).abs() < 0.51) return i;
    }
    return _papers.length - 1;
  }

  void _startJob(BuildContext context, AppState state) {
    if (!state.device.isReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('设备未就绪：请到「机器」页连接，或使用 Mock 模拟器。')),
      );
      return;
    }
    final ok = state.startJob();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? '作业已开始：${state.device.jobTotal} 行' : (state.lastError ?? '无法开始作业'))),
    );
  }
}

class _NumberField extends StatefulWidget {
  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  const _NumberField({required this.label, required this.value, required this.onChanged});

  @override
  State<_NumberField> createState() => _NumberFieldState();
}

class _NumberFieldState extends State<_NumberField> {
  late final TextEditingController _c;

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: widget.value.toStringAsFixed(0));
  }

  @override
  void didUpdateWidget(covariant _NumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.value - widget.value).abs() > 0.01) {
      _c.text = widget.value.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: tsigInput(widget.label),
      onSubmitted: (v) {
        final d = double.tryParse(v);
        if (d != null && d > 0) widget.onChanged(d);
      },
      onChanged: (v) {
        final d = double.tryParse(v);
        if (d != null && d > 0) widget.onChanged(d);
      },
    );
  }
}
