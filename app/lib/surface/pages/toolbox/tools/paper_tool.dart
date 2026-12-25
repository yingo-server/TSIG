/// Paper sizes tool — 93 presets with filter, search and apply-to-page.
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../controller/workspace_controller.dart';
import '../../../view/catalogs/paper_catalog.dart';
import '../../../view/feedback/tsig_feedback.dart';
import '../../../view/foundation/tsig_buttons.dart';
import '../../../view/foundation/tsig_surface.dart';
import '../../../view/inputs/tsig_inputs.dart';
import '../../../view/tokens/tsig_tokens.dart';
import '../../../view/tokens/tsig_tones.dart';
import '../tool_registry.dart';

class PaperToolPage extends StatefulWidget {
  const PaperToolPage({super.key});

  @override
  State<PaperToolPage> createState() => _PaperToolPageState();
}

class _PaperToolPageState extends State<PaperToolPage> {
  final TextEditingController _search = TextEditingController();
  String _category = '全部';
  bool _landscape = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<TsigPaper> get _filtered {
    final q = _search.text.trim().toLowerCase();
    return kTsigPapers.where((p) {
      final catOk = _category == '全部' || p.category == _category;
      final qOk = q.isEmpty || p.name.toLowerCase().contains(q) || p.note.toLowerCase().contains(q) || p.category.toLowerCase().contains(q);
      return catOk && qOk;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final papers = _filtered;
    return TsigToolScaffold(
      title: '纸张规格库',
      subtitle: '93 种标准与创作纸张 · 一键套用页面尺寸',
      icon: Icons.straighten,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _currentCard(context, state),
          TsigSpace.vLg,
          TsigSearchField(
            controller: _search,
            hint: '搜索纸张、开本或用途…',
            onChanged: (_) => setState(() {}),
            onClear: () {
              _search.clear();
              setState(() {});
            },
          ),
          TsigSpace.vMd,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final cat in kTsigPaperCategories) ...[
                  ChoiceChip(
                    label: Text(cat),
                    selected: _category == cat,
                    onSelected: (_) => setState(() => _category = cat),
                  ),
                  TsigSpace.hSm,
                ],
                FilterChip(
                  label: const Text('横向'),
                  selected: _landscape,
                  onSelected: (v) => setState(() => _landscape = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          Text('${papers.length} 个结果', style: Theme.of(context).textTheme.titleSmallEmphasized),
          TsigSpace.vSm,
          LayoutBuilder(builder: (context, c) {
            final cols = c.maxWidth >= 1120 ? 4 : (c.maxWidth >= 760 ? 3 : (c.maxWidth >= 480 ? 2 : 1));
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: papers.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: TsigSpace.md,
                crossAxisSpacing: TsigSpace.md,
                childAspectRatio: cols == 1 ? 4.2 : (cols == 2 ? 2.6 : 2.15),
              ),
              itemBuilder: (context, i) => _PaperCard(
                paper: papers[i],
                selected: _matches(state.page.widthMm, state.page.heightMm, papers[i]),
                landscape: _landscape,
                onApply: () {
                  final p = papers[i];
                  final w = _landscape ? (p.widthMm > p.heightMm ? p.widthMm : p.heightMm) : p.widthMm;
                  final h = _landscape ? (p.widthMm > p.heightMm ? p.heightMm : p.widthMm) : p.heightMm;
                  context.read<WorkspaceController>().setPage(state.page.copyWith(widthMm: w, heightMm: h));
                  showTsigSuccess(context, '已套用 ${p.name}：${w.toStringAsFixed(0)} × ${h.toStringAsFixed(0)} mm');
                },
              ),
            );
          }),
          if (papers.isEmpty) ...[
            const SizedBox(height: TsigSpace.xl),
            const TsigEmptyState(
              icon: Icons.search_off,
              title: '没有匹配的纸张',
              body: '换个关键词，或把分类切回「全部」。',
            ),
          ],
          TsigSpace.vLg,
          const TsigToolIntro(
            text: '纸张尺寸只影响排版与预览。实际书写范围取决于机器行程与原点设置；建议在机器页先回原点再发送大尺寸作业。',
            chips: [
              ('MD3E', TsigTone.primary),
              ('93 预设', TsigTone.secondary),
              ('一键套用', TsigTone.tertiary),
            ],
          ),
        ],
      ),
    );
  }

  bool _matches(double w, double h, TsigPaper p) {
    const eps = 0.51;
    return (w - p.widthMm).abs() < eps && (h - p.heightMm).abs() < eps;
  }

  Widget _currentCard(BuildContext context, WorkspaceController state) {
    return TsigSectionCard(
      title: '当前页面',
      subtitle: '${state.page.widthMm.toStringAsFixed(0)} × ${state.page.heightMm.toStringAsFixed(0)} mm · '
          '${state.page.columns} 栏 · ${state.page.hasGrid ? '格子 ${state.page.gridCols}×${state.page.gridRows}' : '无格子'}',
      trailing: TsigPill('${state.page.contentWidth.toStringAsFixed(0)} × ${state.page.contentHeight.toStringAsFixed(0)} 可写区', tone: TsigTone.secondary),
      child: Wrap(
        spacing: TsigSpace.xs,
        runSpacing: TsigSpace.xs,
        children: [
          TsigPill('左边距 ${state.page.marginLeft.toStringAsFixed(0)}', tone: TsigTone.neutral),
          TsigPill('右边距 ${state.page.marginRight.toStringAsFixed(0)}', tone: TsigTone.neutral),
          TsigPill('上边距 ${state.page.marginTop.toStringAsFixed(0)}', tone: TsigTone.neutral),
          TsigPill('下边距 ${state.page.marginBottom.toStringAsFixed(0)}', tone: TsigTone.neutral),
        ],
      ),
    );
  }
}

class _PaperCard extends StatelessWidget {
  final TsigPaper paper;
  final bool selected;
  final bool landscape;
  final VoidCallback onApply;

  const _PaperCard({
    required this.paper,
    required this.selected,
    required this.landscape,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return TsigCard(
      selected: selected,
      onTap: onApply,
      variant: selected ? TsigCardVariant.tonal : TsigCardVariant.filled,
      padding: const EdgeInsets.all(TsigSpace.md),
      child: Row(
        children: [
          _PaperGlyph(widthMm: paper.widthMm, heightMm: paper.heightMm, landscape: landscape),
          TsigSpace.hMd,
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(paper.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmallEmphasized),
                TsigSpace.vXxs,
                Text(paper.sizeLabel, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                TsigSpace.vXs,
                Row(
                  children: [
                    TsigPill(paper.category, tone: selected ? TsigTone.primary : TsigTone.neutral),
                    if (paper.note.isNotEmpty) ...[
                      TsigSpace.hXs,
                      Flexible(
                        child: Text(paper.note, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Icon(selected ? Icons.check_circle : Icons.chevron_right, color: selected ? scheme.primary : scheme.onSurfaceVariant, size: TsigSizes.iconMd),
        ],
      ),
    );
  }
}

/// Miniature paper aspect preview built from an MD3 surface (no painting).
class _PaperGlyph extends StatelessWidget {
  final double widthMm;
  final double heightMm;
  final bool landscape;

  const _PaperGlyph({required this.widthMm, required this.heightMm, required this.landscape});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final w = landscape ? (widthMm > heightMm ? heightMm : widthMm) : widthMm;
    final h = landscape ? (widthMm > heightMm ? widthMm : heightMm) : heightMm;
    final ratio = (w / h).clamp(0.35, 2.2).toDouble();
    final boxW = ratio >= 1 ? 46.0 : 46.0 * ratio;
    final boxH = ratio >= 1 ? 46.0 / ratio : 46.0;
    return SizedBox(
      width: 50,
      height: 50,
      child: Center(
        child: Container(
          width: boxW,
          height: boxH,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: scheme.outline, width: 1),
          ),
          child: Align(
            alignment: Alignment.topLeft,
            child: Container(
              width: boxW * 0.45,
              height: 2,
              margin: const EdgeInsets.all(3),
              color: scheme.primary.withValues(alpha: 0.55),
            ),
          ),
        ),
      ),
    );
  }
}
