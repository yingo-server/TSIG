/// TSIG FontLab — MD3E font library, metadata, health and glyph preview.
library;

import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controller/workspace_controller.dart';
import '../../../domain/font/gfont_models.dart';
import '../../view/domain/glyph_view.dart';
import '../../view/feedback/tsig_feedback.dart';
import '../../view/foundation/tsig_buttons.dart';
import '../../view/foundation/tsig_surface.dart';
import '../../view/inputs/tsig_inputs.dart';
import '../../view/layout/tsig_layout.dart';
import '../../view/tokens/tsig_tokens.dart';
import '../../view/tokens/tsig_tones.dart';
import '../toolbox/tool_catalog.dart';
import 'font_specimen_page.dart';
import '../toolbox/tool_registry.dart';

class FontLabPage extends StatefulWidget {
  const FontLabPage({super.key});

  @override
  State<FontLabPage> createState() => _FontLabPageState();
}

class _FontLabPageState extends State<FontLabPage> {
  final TextEditingController _glyphText = TextEditingController(text: '点石成金TSIG');
  int _glyphPage = 0;

  @override
  void dispose() {
    _glyphText.dispose();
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
        showTsigSuccess(context, '已导入 ${file.name}');
      } else {
        showTsigError(context, state.lastError ?? '导入失败');
      }
    } catch (e) {
      if (!mounted) return;
      showTsigError(context, '导入失败：$e');
    }
  }

  void _openTool(BuildContext context, String id) {
    final tools = buildTsigTools();
    final entry = tools.firstWhere((t) => t.id == id);
    Navigator.of(context).push(MaterialPageRoute<void>(builder: entry.builder));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final window = TsigBreakpoints.of(MediaQuery.sizeOf(context).width);
    final wide = window == TsigWindowSize.expanded || window == TsigWindowSize.large || window == TsigWindowSize.extraLarge;
    final selected = state.selectedFont;
    return SingleChildScrollView(
      padding: TsigInsets.page(window),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: TsigSizes.contentMax),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TsigPageHeader(
                title: '字库工坊',
                subtitle: '${state.fonts.length} 个已加载字库 · gfont v3–v8 + enjoy · tfont',
                leading: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(color: Theme.of(context).colorScheme.tertiaryContainer, borderRadius: TsigShapes.rLg),
                  alignment: Alignment.center,
                  child: Icon(Icons.font_download_outlined, size: TsigSizes.iconLg, color: Theme.of(context).colorScheme.onTertiaryContainer),
                ),
                actions: [
                  TsigOutlinedButton(label: '体检', icon: Icons.monitor_heart_outlined, size: TsigButtonSize.small, onPressed: () => _openTool(context, 'font-health')),
                  TsigOutlinedButton(label: '样张', icon: Icons.article_outlined, size: TsigButtonSize.small, onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const FontSpecimenPage()))),
                  TsigFilledButton(label: '导入字库', icon: Icons.file_open_outlined, size: TsigButtonSize.small, onPressed: _importFont),
                ],
              ),
              if (state.fonts.isEmpty)
                const TsigEmptyState(
                  icon: Icons.font_download_outlined,
                  title: '还没有字库',
                  body: '导入 .gfont（KDraw 单线字库）或 .tfont（TSIG 随机访问字库）开始。',
                )
              else if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 360, child: _fontList(context, state)),
                    TsigSpace.hLg,
                    Expanded(child: selected == null ? const SizedBox.shrink() : _fontDetail(context, state, selected)),
                  ],
                )
              else ...[
                _fontList(context, state),
                if (selected != null) ...[TsigSpace.vLg, _fontDetail(context, state, selected)],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _fontList(BuildContext context, WorkspaceController state) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return TsigSectionCard(
      title: '字库列表',
      subtitle: '按加载顺序自动回退补字',
      trailing: TsigPill('${state.fonts.length}', tone: TsigTone.primary),
      child: Column(
        children: [
          for (var i = 0; i < state.fonts.length; i++) ...[
            if (i > 0) const Divider(),
            _FontListTile(
              index: i,
              selected: i == state.selectedFontIndex,
              onTap: () => context.read<WorkspaceController>().selectFont(i),
            ),
          ],
          if (state.fonts.isEmpty)
            Padding(
              padding: const EdgeInsets.all(TsigSpace.lg),
              child: Text('暂无字库', style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            ),
        ],
      ),
    );
  }

  Widget _fontDetail(BuildContext context, WorkspaceController state, LoadedFont selected) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final font = selected.font;
    final meta = font.meta;
    final missing = font.missingIn(state.text);
    final unique = state.text.runes.where((c) => c != 0x20 && c != 0x0A && c != 0x0D).toSet();
    final coverage = unique.isEmpty ? 1.0 : (unique.length - missing.length) / unique.length;
    final sampleChars = _glyphText.text.runes.toList();
    final pageSize = 12;
    final pages = (sampleChars.length / pageSize).ceil();
    final safePage = _glyphPage.clamp(0, pages == 0 ? 0 : pages - 1);
    final visible = sampleChars.skip(safePage * pageSize).take(pageSize).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TsigCard(
          variant: TsigCardVariant.tonal,
          tone: TsigTone.tertiary,
          padding: const EdgeInsets.all(TsigSpace.xl),
          child: Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(color: scheme.surface, borderRadius: TsigShapes.rXl),
                alignment: Alignment.center,
                child: Text(
                  String.fromCharCode(_firstGlyph(font) ?? 0x5B57),
                  style: theme.textTheme.headlineMediumEmphasized,
                ),
              ),
              TsigSpace.hLg,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(meta.name.isEmpty ? selected.fileName : meta.name, style: theme.textTheme.headlineSmallEmphasized),
                    TsigSpace.vXs,
                    Text(
                      '${meta.author.isEmpty ? '未知作者' : meta.author} · ${selected.fileName}',
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    TsigSpace.vMd,
                    Wrap(
                      spacing: TsigSpace.sm,
                      runSpacing: TsigSpace.sm,
                      children: [
                        TsigPill('v${meta.version}', tone: TsigTone.primary),
                        TsigPill(meta.container, tone: TsigTone.secondary),
                        TsigPill(selected.format.toUpperCase(), tone: TsigTone.tertiary),
                        TsigPill('${font.length} 字形', tone: TsigTone.neutral),
                        TsigPill('覆盖 ${(coverage * 100).toStringAsFixed(0)}%', tone: missing.isEmpty ? TsigTone.tertiary : TsigTone.warning),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        TsigSpace.vLg,
        TsigMetricGrid(
          minItemWidth: 150,
          children: [
            TsigStatCard(label: '字形总数', value: '${font.length}', icon: Icons.font_download_outlined, tone: TsigTone.primary),
            TsigStatCard(label: '声明字数', value: '${meta.declaredGlyphs}', icon: Icons.format_list_numbered, tone: TsigTone.secondary),
            TsigStatCard(label: '解析警告', value: '${font.warnings.length}', icon: Icons.warning_amber_rounded, tone: font.warnings.isEmpty ? TsigTone.tertiary : TsigTone.warning),
            TsigStatCard(label: '当前缺字', value: '${missing.length}', icon: Icons.report_problem_outlined, tone: missing.isEmpty ? TsigTone.tertiary : TsigTone.danger),
          ],
        ),
        TsigSpace.vLg,
        TsigSectionCard(
          title: '元数据',
          subtitle: '来自加密头（gfont v5+）或 tfont 头部',
          child: TsigKeyValueList(
            items: [
              ('名称', meta.name.isEmpty ? '—' : meta.name),
              ('作者', meta.author.isEmpty ? '—' : meta.author),
              ('描述', meta.description.isEmpty ? '—' : meta.description),
              ('vendor', meta.vendor.isEmpty ? '—' : meta.vendor),
              ('type', '${meta.typeName} (${meta.fontType})'),
              ('boundary', '${meta.boundary}'),
              ('password', meta.password.isEmpty ? '—' : meta.password),
              if (meta.uuid.isNotEmpty) ('uuid', meta.uuid),
              ('文件', selected.fileName),
            ],
          ),
        ),
        TsigSpace.vLg,
        TsigSectionCard(
          title: '当前文本体检',
          subtitle: missing.isEmpty ? '全部字符都有字形' : '以下字符当前字库无法绘制',
          trailing: TsigPill('${(coverage * 100).toStringAsFixed(0)}%', tone: missing.isEmpty ? TsigTone.tertiary : TsigTone.warning),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TsigProgressRow(
                label: '覆盖 ${unique.length - missing.length} / ${unique.length}',
                value: coverage,
                trailing: '${(coverage * 100).toStringAsFixed(1)}%',
              ),
              if (missing.isNotEmpty) ...[
                TsigSpace.vMd,
                Wrap(
                  spacing: TsigSpace.sm,
                  runSpacing: TsigSpace.sm,
                  children: [for (final cp in missing.take(80)) Chip(label: Text(String.fromCharCode(cp)))],
                ),
              ],
            ],
          ),
        ),
        if (font.warnings.isNotEmpty) ...[
          TsigSpace.vLg,
          for (final w in font.warnings.take(6)) ...[
            TsigBanner(message: w, title: '解析警告', tone: TsigTone.warning),
            TsigSpace.vSm,
          ],
        ],
        TsigSpace.vLg,
        TsigSectionCard(
          title: '字形预览',
          subtitle: '输入字符查看笔画、包围盒与网格',
          trailing: TsigPill('${sampleChars.length} 字符', tone: TsigTone.neutral),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TsigTextField(
                label: '预览字符',
                hint: '例如：点石成金 TSIG',
                controller: _glyphText,
                prefixIcon: Icons.text_fields,
                onChanged: (_) => setState(() => _glyphPage = 0),
              ),
              TsigSpace.vMd,
              if (pages > 1)
                Row(
                  children: [
                    const Spacer(),
                    IconButton(tooltip: '上一页', onPressed: safePage > 0 ? () => setState(() => _glyphPage = safePage - 1) : null, icon: const Icon(Icons.chevron_left)),
                    Text('${safePage + 1} / $pages'),
                    IconButton(tooltip: '下一页', onPressed: safePage < pages - 1 ? () => setState(() => _glyphPage = safePage + 1) : null, icon: const Icon(Icons.chevron_right)),
                  ],
                ),
              Wrap(
                spacing: TsigSpace.md,
                runSpacing: TsigSpace.md,
                children: [
                  for (final cp in visible)
                    SizedBox(
                      width: 112,
                      child: Column(
                        children: [
                          if (font.glyphs[cp] != null)
                            GlyphView(glyph: font.glyphs[cp], size: 104, showGuides: true)
                          else
                            MissingGlyphBox(cp, size: 104),
                          TsigSpace.vXs,
                          Text(String.fromCharCode(cp), style: theme.textTheme.titleSmallEmphasized),
                          Text(
                            font.glyphs[cp] == null
                                ? 'U+${cp.toRadixString(16).toUpperCase()}'
                                : '${font.glyphs[cp]!.strokes.length} 笔 · ${font.glyphs[cp]!.rawPointCount} 点',
                            style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              if (visible.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(TsigSpace.xl),
                  child: Center(child: Text('输入字符后显示字形预览')),
                ),
            ],
          ),
        ),
        TsigSpace.vLg,
        TsigButtonBar(children: [
          TsigOutlinedButton(label: '打开字库体检', icon: Icons.monitor_heart_outlined, onPressed: () => _openTool(context, 'font-health')),
          TsigOutlinedButton(label: '字形画廊', icon: Icons.grid_view_outlined, onPressed: () => _openTool(context, 'glyph-gallery')),
          TsigOutlinedButton(label: '字体对比', icon: Icons.compare_arrows, onPressed: () => _openTool(context, 'font-compare')),
        ]),
      ],
    );
  }

  int? _firstGlyph(GFont font) {
    if (font.glyphs.isEmpty) return null;
    final keys = font.glyphs.keys.toList()..sort();
    for (final cp in keys) {
      if (cp >= 0x4E00 && cp <= 0x9FFF) return cp;
    }
    return keys.first;
  }
}

class _FontListTile extends StatelessWidget {
  final int index;
  final bool selected;
  final VoidCallback onTap;

  const _FontListTile({required this.index, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    if (index >= state.fonts.length) return const SizedBox.shrink();
    final loaded = state.fonts[index];
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      borderRadius: TsigShapes.rMd,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: TsigSpace.sm, vertical: TsigSpace.sm),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: selected ? scheme.primaryContainer : scheme.surfaceContainerHighest,
                borderRadius: TsigShapes.rMd,
              ),
              alignment: Alignment.center,
              child: Icon(
                selected ? Icons.font_download : Icons.font_download_outlined,
                size: TsigSizes.iconSm,
                color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
              ),
            ),
            TsigSpace.hMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(loaded.displayName, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyLargeEmphasized),
                  Text(
                    '${loaded.format.toUpperCase()} · ${loaded.font.length} 字 · v${loaded.font.meta.version}${loaded.builtin ? ' · 内置' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (selected) Icon(Icons.check_circle, color: scheme.primary, size: TsigSizes.iconMd),
          ],
        ),
      ),
    );
  }
}
