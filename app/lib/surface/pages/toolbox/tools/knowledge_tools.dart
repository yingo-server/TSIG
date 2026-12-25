/// Knowledge & reference tools built on extended catalogs.
library;

import 'package:material_ui/material_ui.dart';

import '../../../view/catalogs/extended_catalogs.dart';
import '../../../view/data/tsig_data.dart';
import '../../../view/foundation/tsig_surface.dart';
import '../../../view/inputs/tsig_inputs.dart';
import '../../../view/tokens/tsig_tokens.dart';
import '../../../view/tokens/tsig_tones.dart';
import '../tool_registry.dart';

class TipsToolPage extends StatefulWidget {
  const TipsToolPage({super.key});

  @override
  State<TipsToolPage> createState() => _TipsToolPageState();
}

class _TipsToolPageState extends State<TipsToolPage> {
  final _search = TextEditingController();
  String _cat = '全部';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final items = kTsigTips.where((t) {
      final okCat = _cat == '全部' || t.category == _cat;
      final okQ = q.isEmpty || t.title.toLowerCase().contains(q) || t.body.toLowerCase().contains(q) || t.category.toLowerCase().contains(q);
      return okCat && okQ;
    }).toList();
    return TsigToolScaffold(
      title: '创作与协议技巧',
      subtitle: '${kTsigTips.length} 条排版、字库、机器、协议与设计技巧',
      icon: Icons.tips_and_updates_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigSearchField(
            controller: _search,
            hint: '搜索技巧…',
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
                for (final c in kTipCategories) ...[
                  ChoiceChip(label: Text(c), selected: _cat == c, onSelected: (_) => setState(() => _cat = c)),
                  TsigSpace.hSm,
                ],
              ],
            ),
          ),
          TsigSpace.vLg,
          if (items.isEmpty)
            const TsigEmptyState(icon: Icons.search_off, title: '没有匹配的技巧', body: '换个关键词或切换分类。')
          else
            TsigListCard(
              children: [
                for (final t in items)
                  ExpansionTile(
                    shape: const RoundedRectangleBorder(borderRadius: TsigShapes.rMd),
                    collapsedShape: const RoundedRectangleBorder(borderRadius: TsigShapes.rMd),
                    leading: Container(
                      padding: const EdgeInsets.symmetric(horizontal: TsigSpace.sm, vertical: TsigSpace.xxs),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        borderRadius: TsigShapes.rSm,
                      ),
                      child: Text(t.category, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSecondaryContainer)),
                    ),
                    title: Text(t.title, style: Theme.of(context).textTheme.titleSmallEmphasized),
                    childrenPadding: const EdgeInsets.fromLTRB(TsigSpace.xl, 0, TsigSpace.lg, TsigSpace.lg),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(t.body, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.5)),
                      ),
                    ],
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class GlossaryToolPage extends StatefulWidget {
  const GlossaryToolPage({super.key});

  @override
  State<GlossaryToolPage> createState() => _GlossaryToolPageState();
}

class _GlossaryToolPageState extends State<GlossaryToolPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final items = kTsigGlossary.where((g) => q.isEmpty || g.term.toLowerCase().contains(q) || g.definition.toLowerCase().contains(q)).toList();
    return TsigToolScaffold(
      title: '术语表',
      subtitle: '${kTsigGlossary.length} 个 TSIG / MD3E / 协议术语',
      icon: Icons.menu_book_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigSearchField(
            controller: _search,
            hint: '搜索术语…',
            onChanged: (_) => setState(() {}),
            onClear: () {
              _search.clear();
              setState(() {});
            },
          ),
          TsigSpace.vLg,
          if (items.isEmpty)
            const TsigEmptyState(icon: Icons.search_off, title: '没有找到术语', body: '换一个关键词试试。')
          else
            TsigListCard(
              children: [
                for (final g in items)
                  ListTile(
                    title: Text(g.term, style: Theme.of(context).textTheme.titleSmallEmphasized),
                    subtitle: Text(g.definition, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.4)),
                    leading: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: TsigShapes.rMd),
                      alignment: Alignment.center,
                      child: Text(g.term.characters.first.toUpperCase(), style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Theme.of(context).colorScheme.onPrimaryContainer)),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class GcodeFullReferenceToolPage extends StatefulWidget {
  const GcodeFullReferenceToolPage({super.key});

  @override
  State<GcodeFullReferenceToolPage> createState() => _GcodeFullReferenceToolPageState();
}

class _GcodeFullReferenceToolPageState extends State<GcodeFullReferenceToolPage> {
  final _search = TextEditingController();
  bool _onlyG = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final rows = kTsigGcodeRef.where((r) {
      if (_onlyG && !r.code.startsWith('G')) return false;
      return q.isEmpty || r.code.toLowerCase().contains(q) || r.name.toLowerCase().contains(q) || r.note.toLowerCase().contains(q);
    }).toList();
    return TsigToolScaffold(
      title: 'G-code 完整速查',
      subtitle: '${kTsigGcodeRef.length} 条 G / M 指令',
      icon: Icons.menu_book_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigSearchField(
            controller: _search,
            hint: '搜索指令或说明…',
            onChanged: (_) => setState(() {}),
            onClear: () {
              _search.clear();
              setState(() {});
            },
          ),
          TsigSpace.vSm,
          FilterChip(
            label: const Text('只看 G 指令'),
            selected: _onlyG,
            onSelected: (v) => setState(() => _onlyG = v),
          ),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['指令', '名称', '说明'],
            rows: [for (final r in rows) [r.code, r.name, r.note]],
          ),
          if (rows.isEmpty) ...[
            TsigSpace.vXl,
            const TsigEmptyState(icon: Icons.search_off, title: '没有匹配的指令', body: '换个关键词或关闭过滤。'),
          ],
        ],
      ),
    );
  }
}

class IconGalleryToolPage extends StatefulWidget {
  const IconGalleryToolPage({super.key});

  @override
  State<IconGalleryToolPage> createState() => _IconGalleryToolPageState();
}

class _IconGalleryToolPageState extends State<IconGalleryToolPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final items = kTsigIconRefs.where((i) => q.isEmpty || i.name.toLowerCase().contains(q)).toList();
    return TsigToolScaffold(
      title: '图标参考',
      subtitle: '${kTsigIconRefs.length} 个常用 Material 图标与命名',
      icon: Icons.interests_outlined,
      tone: TsigTone.primary,
      maxWidth: 1120,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigSearchField(
            controller: _search,
            hint: '搜索图标名（如 print / timer）…',
            onChanged: (_) => setState(() {}),
            onClear: () {
              _search.clear();
              setState(() {});
            },
          ),
          TsigSpace.vLg,
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 128,
              mainAxisSpacing: TsigSpace.sm,
              crossAxisSpacing: TsigSpace.sm,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (context, i) {
              final ref = items[i];
              final scheme = Theme.of(context).colorScheme;
              return TsigCard(
                padding: const EdgeInsets.all(TsigSpace.sm),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(ref.icon, size: TsigSizes.iconLg, color: scheme.primary),
                    TsigSpace.vXs,
                    Text(ref.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelSmall),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

List<TsigToolEntry> buildKnowledgeTools() => [
      TsigToolEntry(
        id: 'tips',
        title: '创作与协议技巧',
        subtitle: '85 条排版、字库、机器、协议与设计技巧',
        category: '参考与帮助',
        icon: Icons.tips_and_updates_outlined,
        tone: TsigTone.secondary,
        keywords: ['技巧', '提示', '排版', '字库', '设计'],
        builder: _tips,
      ),
      TsigToolEntry(
        id: 'glossary',
        title: '术语表',
        subtitle: '61 个 TSIG / MD3E / 协议术语',
        category: '参考与帮助',
        icon: Icons.menu_book_outlined,
        tone: TsigTone.primary,
        keywords: ['术语', '词典', 'gfont', 'MD3E'],
        builder: _glossary,
      ),
      TsigToolEntry(
        id: 'gcode-full-ref',
        title: 'G-code 完整速查',
        subtitle: '49 条 G / M 指令表',
        category: 'G-code',
        icon: Icons.menu_book_outlined,
        tone: TsigTone.tertiary,
        keywords: ['G-code', 'G0', 'G1', 'M3', 'M115', '速查'],
        builder: _gcodeFull,
      ),
      TsigToolEntry(
        id: 'icon-gallery',
        title: '图标参考',
        subtitle: '143 个 Material 图标与命名',
        category: 'MD3E',
        icon: Icons.interests_outlined,
        tone: TsigTone.primary,
        keywords: ['图标', 'icon', 'Material', 'MD3E'],
        builder: _icons,
      ),
    ];

Widget _tips(BuildContext context) => const TipsToolPage();
Widget _glossary(BuildContext context) => const GlossaryToolPage();
Widget _gcodeFull(BuildContext context) => const GcodeFullReferenceToolPage();
Widget _icons(BuildContext context) => const IconGalleryToolPage();
