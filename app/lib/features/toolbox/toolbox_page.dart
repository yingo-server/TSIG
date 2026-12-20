import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../widgets/tsig_widgets.dart';
import 'tools.dart';

class ToolboxPage extends StatefulWidget {
  const ToolboxPage({super.key});

  @override
  State<ToolboxPage> createState() => _ToolboxPageState();
}

class _ToolboxPageState extends State<ToolboxPage> {
  final TextEditingController _search = TextEditingController();
  late final List<ToolEntry> _tools = buildToolRegistry();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<ToolEntry> get _filtered {
    final q = _search.text.trim().toLowerCase();
    if (q.isEmpty) return _tools;
    return _tools.where((t) {
      return t.title.toLowerCase().contains(q) ||
          t.subtitle.toLowerCase().contains(q) ||
          t.group.toLowerCase().contains(q) ||
          t.keywords.any((k) => k.toLowerCase().contains(q));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tools = _filtered;
    final groups = <String, List<ToolEntry>>{};
    for (final t in tools) {
      groups.putIfAbsent(t.group, () => []).add(t);
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const TsigIcon(TsigIcons.toolbox, size: 20, color: TsigColors.gold),
              const SizedBox(width: 8),
              Text('工具箱', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const Spacer(),
              StatusPill('${_tools.length} 件工具 · 包罗万象', color: TsigColors.gold),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _search,
            decoration: tsigInput('搜索工具', hint: '纸张、G-code、单位、春联、GRBL…', prefix: Icons.search),
            onChanged: (_) => setState(() {}),
          ),
          if (tools.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('没有匹配的工具，换个关键词试试。')),
            ),
          for (final entry in groups.entries) ...[
            const SizedBox(height: 16),
            Text(entry.key, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: TsigColors.gold)),
            const SizedBox(height: 8),
            LayoutBuilder(builder: (context, c) {
              final cols = c.maxWidth >= 1100 ? 4 : (c.maxWidth >= 760 ? 3 : (c.maxWidth >= 480 ? 2 : 1));
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: entry.value.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: cols == 1 ? 3.6 : (cols == 2 ? 2.0 : 1.9),
                ),
                itemBuilder: (context, i) => _ToolTile(entry: entry.value[i]),
              );
            }),
          ],
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _ToolTile extends StatelessWidget {
  final ToolEntry entry;
  const _ToolTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: entry.builder)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              IconBadge(entry.icon, size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(
                      entry.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.62)),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: theme.colorScheme.onSurface.withValues(alpha: 0.35)),
            ],
          ),
        ),
      ),
    );
  }
}
