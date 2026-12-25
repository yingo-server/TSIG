/// Toolbox home — searchable, categorized MD3E tool grid.
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controller/workspace_controller.dart';
import '../../view/foundation/tsig_surface.dart';
import '../../view/inputs/tsig_inputs.dart';
import '../../view/layout/tsig_layout.dart';
import '../../view/tokens/tsig_tokens.dart';
import '../../view/tokens/tsig_tones.dart';
import 'tool_catalog.dart';
import 'tool_registry.dart';

class ToolboxPage extends StatefulWidget {
  const ToolboxPage({super.key});

  @override
  State<ToolboxPage> createState() => _ToolboxPageState();
}

class _ToolboxPageState extends State<ToolboxPage> {
  final TextEditingController _search = TextEditingController();
  late final List<TsigToolEntry> _tools = buildTsigTools();
  String _category = '全部';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<TsigToolEntry> get _filtered {
    final q = _search.text.trim();
    return _tools.where((t) => (_category == '全部' || t.category == _category) && t.matches(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final filtered = _filtered;
    final groups = <String, List<TsigToolEntry>>{};
    for (final t in filtered) {
      groups.putIfAbsent(t.category, () => []).add(t);
    }
    final categories = kToolCategories.where((c) => c == '全部' || _tools.any((t) => t.category == c)).toList();
    return SingleChildScrollView(
      padding: TsigInsets.page(TsigBreakpoints.of(MediaQuery.sizeOf(context).width)),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: TsigSizes.contentMax),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TsigPageHeader(
                title: '工具箱',
                subtitle: '${_tools.length} 件工具 · 排版、字库、G-code、机器、MD3E 参考',
                leading: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(color: scheme.tertiaryContainer, borderRadius: TsigShapes.rLg),
                  alignment: Alignment.center,
                  child: Icon(Icons.handyman_outlined, size: TsigSizes.iconLg, color: scheme.onTertiaryContainer),
                ),
                actions: [
                  TsigPill('MD3E', tone: TsigTone.primary),
                  TsigPill('${state.fonts.length} 字库', tone: TsigTone.secondary),
                ],
              ),
              TsigSearchField(
                controller: _search,
                hint: '搜索工具：纸张、G-code、单位、春联、GRBL、MD3E…',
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
                    for (final cat in categories) ...[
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
              if (filtered.isEmpty)
                const TsigEmptyState(
                  icon: Icons.search_off,
                  title: '没有匹配的工具',
                  body: '试试「纸张」「G-code」「距离」或切换分类。',
                ),
              for (final group in groups.entries) ...[
                Row(
                  children: [
                    Text(group.key, style: theme.textTheme.titleSmallEmphasized?.copyWith(color: scheme.primary)),
                    TsigSpace.hSm,
                    TsigPill('${group.value.length}', tone: TsigTone.neutral),
                    const Expanded(child: Divider(indent: TsigSpace.md)),
                  ],
                ),
                TsigSpace.vMd,
                LayoutBuilder(builder: (context, c) {
                  final cols = c.maxWidth >= 1180 ? 4 : (c.maxWidth >= 820 ? 3 : (c.maxWidth >= 520 ? 2 : 1));
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: group.value.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: TsigSpace.md,
                      crossAxisSpacing: TsigSpace.md,
                      childAspectRatio: cols == 1 ? 3.9 : (cols == 2 ? 2.25 : 1.95),
                    ),
                    itemBuilder: (context, i) => _ToolCard(tool: group.value[i]),
                  );
                }),
                TsigSpace.vLg,
              ],
              const TsigToolIntro(
                text: '所有工具都是本地计算，不会上传文本、字体或机器配置。带「MD3E」分类的工具可以查看 TSIG 的设计系统与组件实现。',
                chips: [('离线', TsigTone.neutral), ('本地计算', TsigTone.primary), ('MD3E', TsigTone.tertiary)],
              ),
              TsigSpace.vLg,
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  final TsigToolEntry tool;
  const _ToolCard({required this.tool});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final roles = TsigTones.of(context, tool.tone);
    return TsigCard(
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: tool.builder)),
      padding: const EdgeInsets.all(TsigSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: roles.container, borderRadius: TsigShapes.rMd),
                alignment: Alignment.center,
                child: Icon(tool.icon, size: TsigSizes.iconMd, color: roles.onContainer),
              ),
              const Spacer(),
              Icon(Icons.arrow_outward, size: TsigSizes.iconSm, color: scheme.onSurfaceVariant),
            ],
          ),
          const Spacer(),
          Text(tool.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMediumEmphasized),
          TsigSpace.vXs,
          Text(
            tool.subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.35),
          ),
          TsigSpace.vSm,
          Container(
            padding: const EdgeInsets.symmetric(horizontal: TsigSpace.sm, vertical: 2),
            decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: TsigShapes.rSm),
            child: Text(tool.category, style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }
}
