/// Template gallery — 53 writing templates with paper/typography presets.
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../controller/workspace_controller.dart';
import '../../../../domain/layout/layout_engine.dart';
import '../../../view/catalogs/template_catalog.dart';
import '../../../view/feedback/tsig_feedback.dart';
import '../../../view/foundation/tsig_surface.dart';
import '../../../view/inputs/tsig_inputs.dart';
import '../../../view/tokens/tsig_tokens.dart';
import '../../../view/tokens/tsig_tones.dart';
import '../tool_registry.dart';

class TemplateToolPage extends StatefulWidget {
  const TemplateToolPage({super.key});

  @override
  State<TemplateToolPage> createState() => _TemplateToolPageState();
}

class _TemplateToolPageState extends State<TemplateToolPage> {
  final TextEditingController _search = TextEditingController();
  String _category = '全部';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<TsigTemplate> get _filtered {
    final q = _search.text.trim().toLowerCase();
    return kTsigTemplates.where((t) {
      final catOk = _category == '全部' || t.category == _category;
      final qOk = q.isEmpty || t.name.toLowerCase().contains(q) || t.note.toLowerCase().contains(q) || t.text.toLowerCase().contains(q);
      return catOk && qOk;
    }).toList();
  }

  void _apply(BuildContext context, TsigTemplate t) {
    final state = context.read<WorkspaceController>();
    state.setText(t.text);
    state.setTextSpec(state.textSpec.copyWith(
      fontSizeMm: t.fontSize,
      lineSpacingMm: t.lineSpacing,
      align: t.align == 1 ? TextAlignH.center : (t.align == 2 ? TextAlignH.right : TextAlignH.left),
    ));
    state.setPage(state.page.copyWith(
      widthMm: t.widthMm,
      heightMm: t.heightMm,
      gridCols: t.gridCols,
      gridRows: t.gridRows,
      columns: 1,
    ));
    showTsigSuccess(context, '已套用模板：${t.name}');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final templates = _filtered;
    return TsigToolScaffold(
      title: '模板与文案',
      subtitle: '${kTsigTemplates.length} 个模板 · 书法 / 信札 / 请柬 / 奖状 / 练字 / 卡片',
      icon: Icons.dashboard_customize_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigSearchField(
            controller: _search,
            hint: '搜索模板、文案或用途…',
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
                for (final cat in kTsigTemplateCategories) ...[
                  ChoiceChip(
                    label: Text(cat),
                    selected: _category == cat,
                    onSelected: (_) => setState(() => _category = cat),
                  ),
                  TsigSpace.hSm,
                ],
              ],
            ),
          ),
          TsigSpace.vLg,
          Row(
            children: [
              Expanded(child: Text('${templates.length} 个模板', style: theme.textTheme.titleSmallEmphasized)),
              TsigPill('点按卡片套用到创作台', tone: TsigTone.neutral),
            ],
          ),
          TsigSpace.vMd,
          LayoutBuilder(builder: (context, c) {
            final cols = c.maxWidth >= 1120 ? 3 : (c.maxWidth >= 720 ? 2 : 1);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: templates.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: TsigSpace.md,
                crossAxisSpacing: TsigSpace.md,
                childAspectRatio: cols == 1 ? 2.7 : 1.9,
              ),
              itemBuilder: (context, i) => _TemplateCard(template: templates[i], onApply: () => _apply(context, templates[i])),
            );
          }),
          if (templates.isEmpty) ...[
            TsigSpace.vXl,
            const TsigEmptyState(icon: Icons.search_off, title: '没有匹配的模板', body: '试试「春联」「信笺」「A5」或切换分类。'),
          ],
          TsigSpace.vLg,
          const TsigToolIntro(
            text: '模板只覆盖文本、页面尺寸、字号、行距、对齐与格子；不会修改当前字体。套用后可以继续在创作台调整任意参数。',
            chips: [('53 模板', TsigTone.primary), ('页面预设', TsigTone.secondary), ('可继续编辑', TsigTone.tertiary)],
          ),
        ],
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  final TsigTemplate template;
  final VoidCallback onApply;

  const _TemplateCard({required this.template, required this.onApply});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final previewLines = template.text.split('\n').where((l) => l.trim().isNotEmpty).take(4).toList();
    return TsigCard(
      onTap: onApply,
      padding: const EdgeInsets.all(TsigSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: TsigSpace.sm, vertical: TsigSpace.xxs),
                decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: TsigShapes.rSm),
                child: Text(template.category, style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSecondaryContainer)),
              ),
              const Spacer(),
              Icon(Icons.arrow_forward, size: TsigSizes.iconSm, color: scheme.onSurfaceVariant),
            ],
          ),
          TsigSpace.vMd,
          Text(template.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMediumEmphasized),
          TsigSpace.vSm,
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(TsigSpace.md),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest,
                borderRadius: TsigShapes.rMd,
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: previewLines.isEmpty
                  ? Center(child: Text('空白版面', style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final line in previewLines)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: Text(
                              line,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurface, height: 1.4),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
          TsigSpace.vMd,
          Wrap(
            spacing: TsigSpace.xs,
            runSpacing: TsigSpace.xs,
            children: [
              TsigPill(template.sizeLabel, tone: TsigTone.neutral),
              TsigPill('${template.fontSize.toStringAsFixed(0)} mm', tone: TsigTone.neutral),
              if (template.hasGrid) TsigPill('${template.gridCols}×${template.gridRows} 格', tone: TsigTone.secondary),
              TsigPill(template.alignLabel, tone: TsigTone.neutral),
            ],
          ),
        ],
      ),
    );
  }
}
