/// Font health, glyph gallery and font comparison tools.
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../controller/workspace_controller.dart';
import '../../../../domain/font/gfont_models.dart';
import '../../../../domain/layout/layout_engine.dart';
import '../../../view/domain/glyph_view.dart';
import '../../../view/foundation/tsig_surface.dart';
import '../../../view/inputs/tsig_inputs.dart';
import '../../../view/tokens/tsig_tokens.dart';
import '../../../view/tokens/tsig_tones.dart';
import '../../studio/page_preview.dart';
import '../tool_registry.dart';

class FontHealthToolPage extends StatelessWidget {
  const FontHealthToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final selected = state.selectedFont;
    if (selected == null) {
      return const TsigToolScaffold(
        title: '字库体检',
        subtitle: '检查当前字体的覆盖、结构与字形质量',
        icon: Icons.monitor_heart_outlined,
        child: TsigEmptyState(
          icon: Icons.font_download_outlined,
          title: '还没有字库',
          body: '到字库工坊导入 .gfont 或 .tfont 后再回来体检。',
        ),
      );
    }
    final font = selected.font;
    final meta = font.meta;
    final missing = font.missingIn(state.text);
    final emptyGlyphs = font.glyphs.values.where((g) => g.strokes.isEmpty).length;
    final bezier = font.glyphs.values.where((g) => g.bezierCount > 0).length;
    final priorities = font.glyphs.values.where((g) => g.priority != 0).length;
    final heights = font.glyphs.values.map((g) => g.bounds?.height ?? 0).where((h) => h > 0).toList()..sort();
    final widths = font.glyphs.values.map((g) => g.bounds?.width ?? 0).where((w) => w > 0).toList()..sort();
    final medianH = heights.isEmpty ? 0.0 : heights[heights.length ~/ 2];
    final medianW = widths.isEmpty ? 0.0 : widths[widths.length ~/ 2];
    final unique = state.text.runes.where((c) => c != 0x20 && c != 0x0A && c != 0x0D).toSet();
    final coverage = unique.isEmpty ? 1.0 : (unique.length - missing.length) / unique.length;
    return TsigToolScaffold(
      title: '字库体检',
      subtitle: '${selected.displayName} · ${selected.format.toUpperCase()} · ${font.length} 字形',
      icon: Icons.monitor_heart_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(label: '字形总数', value: '${font.length}', icon: Icons.font_download_outlined, tone: TsigTone.primary),
              TsigStatCard(label: '解析警告', value: '${font.warnings.length}', icon: Icons.warning_amber_rounded, tone: font.warnings.isEmpty ? TsigTone.tertiary : TsigTone.warning),
              TsigStatCard(label: '空字形', value: '$emptyGlyphs', icon: Icons.cloud_off_outlined, tone: emptyGlyphs == 0 ? TsigTone.tertiary : TsigTone.danger),
              TsigStatCard(label: '含贝塞尔', value: '$bezier', icon: Icons.gesture, tone: TsigTone.secondary),
              TsigStatCard(label: '带优先级', value: '$priorities', icon: Icons.low_priority, tone: TsigTone.primary),
              TsigStatCard(label: '当前文本覆盖', value: '${(coverage * 100).toStringAsFixed(0)}%', icon: Icons.check_circle_outline, tone: coverage >= 0.99 ? TsigTone.tertiary : TsigTone.warning),
            ],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '元数据',
            subtitle: '来自 gfont 加密头 / tfont 头部',
            trailing: TsigPill('v${meta.version} · ${meta.container}', tone: TsigTone.neutral),
            child: TsigKeyValueList(
              items: [
                ('名称', meta.name.isEmpty ? '—' : meta.name),
                ('作者', meta.author.isEmpty ? '—' : meta.author),
                ('描述', meta.description.isEmpty ? '—' : meta.description),
                ('vendor', meta.vendor.isEmpty ? '—' : meta.vendor),
                ('类型', meta.typeName),
                ('boundary', '${meta.boundary}'),
                ('声明字数', '${meta.declaredGlyphs}'),
                ('实际字形', '${font.length}'),
                ('密码字段', meta.password.isEmpty ? '—' : meta.password),
                if (meta.uuid.isNotEmpty) ('UUID', meta.uuid),
                ('文件', selected.fileName),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '字形几何',
            subtitle: '中位字高与字宽用于字号校准与排版估算',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: TsigSpace.sm,
                  runSpacing: TsigSpace.sm,
                  children: [
                    TsigPill('中位字高 ${medianH.toStringAsFixed(0)}', tone: TsigTone.primary),
                    TsigPill('中位字宽 ${medianW.toStringAsFixed(0)}', tone: TsigTone.secondary),
                    TsigPill('非压缩字形 ${font.nonZipped}', tone: TsigTone.neutral),
                    TsigPill('容器 ${meta.container}', tone: TsigTone.neutral),
                  ],
                ),
                if (font.warnings.isNotEmpty) ...[
                  TsigSpace.vMd,
                  for (final w in font.warnings.take(8))
                    Padding(
                      padding: const EdgeInsets.only(bottom: TsigSpace.xs),
                      child: TsigBanner(message: w, tone: TsigTone.warning, title: '解析警告'),
                    ),
                ],
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '当前文本缺字',
            subtitle: missing.isEmpty ? '当前字体覆盖创作台文本的全部字符' : '以下字符不会被当前字体绘制',
            trailing: TsigPill(missing.isEmpty ? '完整' : '缺 ${missing.length} 字', tone: missing.isEmpty ? TsigTone.tertiary : TsigTone.danger),
            child: missing.isEmpty
                ? Row(
                    children: [
                      Icon(Icons.check_circle_outline, color: Theme.of(context).colorScheme.tertiary),
                      TsigSpace.hSm,
                      const Expanded(child: Text('所有字符都有字形，可以放心书写。')),
                    ],
                  )
                : Wrap(
                    spacing: TsigSpace.sm,
                    runSpacing: TsigSpace.sm,
                    children: [
                      for (final cp in missing.take(120)) Chip(label: Text(String.fromCharCode(cp))),
                    ],
                  ),
          ),
          TsigSpace.vLg,
          const TsigToolIntro(
            text: 'gfont 的 v5+ 加密头、ZIP 字形、非压缩字形区与尾部 priority 都存在实现差异。TSIG 采用宽松解析并记录警告，体检结果只影响提示，不会改动字库文件。',
            chips: [('只读', TsigTone.neutral), ('gfont / tfont', TsigTone.primary)],
          ),
        ],
      ),
    );
  }
}

class GlyphGalleryToolPage extends StatefulWidget {
  const GlyphGalleryToolPage({super.key});

  @override
  State<GlyphGalleryToolPage> createState() => _GlyphGalleryToolPageState();
}

class _GlyphGalleryToolPageState extends State<GlyphGalleryToolPage> {
  final TextEditingController _search = TextEditingController();
  int _page = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final selected = state.selectedFont;
    if (selected == null) {
      return const TsigToolScaffold(
        title: '字形画廊',
        subtitle: '浏览字体中的全部字形',
        icon: Icons.grid_view_outlined,
        child: TsigEmptyState(title: '还没有字库', body: '导入字库后即可浏览字形。'),
      );
    }
    final font = selected.font;
    final q = _search.text.trim();
    final codes = font.glyphs.keys.where((cp) {
      if (q.isEmpty) return true;
      if (q.length == 1) return cp == q.runes.first;
      if (RegExp(r'^[0-9a-fA-F]{2,6}$').hasMatch(q)) {
        final n = int.tryParse(q, radix: 16);
        if (n != null && n == cp) return true;
      }
      return String.fromCharCode(cp).contains(q);
    }).toList()..sort();
    const pageSize = 48;
    final pageCount = (codes.length / pageSize).ceil();
    final safePage = _page.clamp(0, pageCount == 0 ? 0 : pageCount - 1);
    final slice = codes.skip(safePage * pageSize).take(pageSize).toList();
    return TsigToolScaffold(
      title: '字形画廊',
      subtitle: '${selected.displayName} · ${font.length} 字形 · 每页 $pageSize',
      icon: Icons.grid_view_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigSearchField(
            controller: _search,
            hint: '输入字符，或 4 位十六进制码点（如 70B9）',
            onChanged: (_) => setState(() => _page = 0),
            onClear: () {
              _search.clear();
              setState(() => _page = 0);
            },
          ),
          TsigSpace.vMd,
          Row(
            children: [
              Expanded(child: Text('${codes.length} 个字形', style: Theme.of(context).textTheme.titleSmallEmphasized)),
              IconButton(
                tooltip: '上一页',
                onPressed: safePage > 0 ? () => setState(() => _page = safePage - 1) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Text('${safePage + 1} / ${pageCount == 0 ? 1 : pageCount}'),
              IconButton(
                tooltip: '下一页',
                onPressed: safePage < pageCount - 1 ? () => setState(() => _page = safePage + 1) : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          TsigSpace.vSm,
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: slice.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 130,
              mainAxisSpacing: TsigSpace.md,
              crossAxisSpacing: TsigSpace.md,
              childAspectRatio: 0.86,
            ),
            itemBuilder: (context, i) {
              final cp = slice[i];
              final glyph = font.glyphs[cp]!;
              return TsigCard(
                padding: const EdgeInsets.all(TsigSpace.sm),
                child: Column(
                  children: [
                    Expanded(child: GlyphView(glyph: glyph, size: 92, showGuides: false)),
                    TsigSpace.vXs,
                    Text(String.fromCharCode(cp), style: Theme.of(context).textTheme.titleSmallEmphasized),
                    Text(
                      'U+${cp.toRadixString(16).toUpperCase().padLeft(4, '0')} · ${glyph.strokes.length}笔',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
          if (slice.isEmpty) ...[
            TsigSpace.vXl,
            const TsigEmptyState(icon: Icons.search_off, title: '没有找到字形', body: '试试其他字符或十六进制码点。'),
          ],
        ],
      ),
    );
  }
}

class FontCompareToolPage extends StatelessWidget {
  const FontCompareToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final sample = state.text.isEmpty ? '点石成金' : state.text;
    return TsigToolScaffold(
      title: '字体对比',
      subtitle: '用同一段文字比较所有已加载字体',
      icon: Icons.compare_arrows,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.fonts.isEmpty)
            const TsigEmptyState(title: '还没有字库', body: '到字库工坊导入第一个字体。')
          else
            for (var i = 0; i < state.fonts.length; i++) ...[
              if (i > 0) TsigSpace.vLg,
              _FontCompareCard(index: i, sample: sample),
            ],
          TsigSpace.vLg,
          const TsigToolIntro(
            text: '对比卡片使用与创作台相同的排版引擎生成缩略页；缺字会被跳过并记录。',
            chips: [('同文对比', TsigTone.primary), ('最多 5 行', TsigTone.neutral)],
          ),
        ],
      ),
    );
  }
}

class _FontCompareCard extends StatelessWidget {
  final int index;
  final String sample;

  const _FontCompareCard({required this.index, required this.sample});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    if (index >= state.fonts.length) return const SizedBox.shrink();
    final loaded = state.fonts[index];
    final layout = LayoutEngine.layout(
      text: sample,
      fonts: [loaded.font],
      page: const PageSpec(widthMm: 120, heightMm: 56, marginLeft: 4, marginRight: 4, marginTop: 4, marginBottom: 4),
      spec: const TextSpec(fontSizeMm: 9, lineSpacingMm: 2),
    );
    return TsigSectionCard(
      title: loaded.displayName,
      subtitle: '${loaded.format} · ${loaded.font.length} 字形 · v${loaded.font.meta.version}',
      trailing: index == state.selectedFontIndex
          ? TsigPill('当前字体', tone: TsigTone.primary)
          : TextButton(
              onPressed: () => context.read<WorkspaceController>().selectFont(index),
              child: const Text('设为当前'),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: TsigShapes.rMd,
            child: PagePreview(result: layout, showGrid: true, showTravel: false, showMargins: false),
          ),
          if (layout.missing.isNotEmpty) ...[
            TsigSpace.vSm,
            Text(
              '缺字：${layout.missing.take(16).map(String.fromCharCode).join(' ')}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}
