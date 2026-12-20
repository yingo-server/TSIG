import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../core/app_state.dart';
import '../../widgets/tsig_widgets.dart';

class HomePage extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const HomePage({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);
    final fonts = state.fonts;
    final sel = state.selectedFont;
    final layout = state.layout;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Hero(state: state, onNavigate: onNavigate),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _Stat(label: '已加载字库', value: '${fonts.length}'),
              _Stat(label: '当前字库', value: sel?.displayName ?? '—'),
              _Stat(label: '字形数', value: '${sel?.font.length ?? 0}'),
              _Stat(label: '排入字形', value: '${layout?.glyphCount ?? 0}'),
              _Stat(label: '页数', value: '${layout?.pages.length ?? 0}'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text('工坊与工具', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              ),
              Text('包罗万象的工具箱', style: theme.textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(builder: (context, c) {
            final cols = c.maxWidth >= 1024 ? 4 : (c.maxWidth >= 640 ? 3 : 2);
            final tiles = <_ModuleTile>[
              _ModuleTile(
                icon: TsigIcons.studio,
                title: '创作台',
                subtitle: '排版 · 预览 · 书写',
                onTap: () => onNavigate(1),
              ),
              _ModuleTile(
                icon: TsigIcons.fontlab,
                title: '字库工坊',
                subtitle: 'gfont 解析 · 体检',
                onTap: () => onNavigate(2),
              ),
              _ModuleTile(
                icon: TsigIcons.machine,
                title: '机器控制',
                subtitle: 'GRBL 兼容层 · 控制台',
                onTap: () => onNavigate(3),
              ),
              _ModuleTile(
                icon: TsigIcons.toolbox,
                title: '工具箱',
                subtitle: '纸规 · G-code · 换算',
                onTap: () => onNavigate(4),
              ),
              _ModuleTile(
                icon: TsigIcons.mdiTemplate,
                title: '模板',
                subtitle: '春联 · 信纸 · 奖状',
                onTap: () => onNavigate(4),
              ),
              _ModuleTile(
                icon: TsigIcons.book,
                title: '白皮书',
                subtitle: 'TSIG 通信规范',
                onTap: () => _showDoc(context, 'TSIG 通信协议白皮书', 'docs/whitepaper/TSIG-Protocol-Whitepaper.md'),
              ),
              _ModuleTile(
                icon: TsigIcons.family,
                title: 'gfont 规范',
                subtitle: 'v3–v8 + enjoy',
                onTap: () => _showDoc(context, 'gfont 字库格式规范', 'docs/whitepaper/gfont-format.md'),
              ),
              _ModuleTile(
                icon: TsigIcons.terminal,
                title: 'CI 反编译',
                subtitle: 'apktool · Frida · jadx',
                onTap: () => _showDoc(context, 'CI 反编译流程', '.github/workflows/decompile.yml'),
              ),
            ];
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tiles.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.75,
              ),
              itemBuilder: (context, i) => tiles[i],
            );
          }),
          const SizedBox(height: 16),
          SectionCard(
            title: '三步开始',
            subtitle: '没有机器？Mock 模拟器把整条链路跑通。',
            icon: TsigIcons.play,
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: () => onNavigate(1),
                  icon: const TsigIcon(TsigIcons.studio, size: 18),
                  label: const Text('创作台排版'),
                ),
                OutlinedButton.icon(
                  onPressed: () => onNavigate(2),
                  icon: const TsigIcon(TsigIcons.family, size: 18),
                  label: const Text('查看字库工坊'),
                ),
                OutlinedButton.icon(
                  onPressed: () => onNavigate(3),
                  icon: const TsigIcon(TsigIcons.link, size: 18),
                  label: const Text('连接机器 / Mock'),
                ),
              ],
            ),
          ),
          if (state.lastError != null) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: TsigColors.cinnabar),
                    const SizedBox(width: 8),
                    Expanded(child: Text(state.lastError!, style: theme.textTheme.bodySmall)),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Center(
            child: Text(
              'TSIG · Transmuting Stone into Gold · 点石成金',
              style: theme.textTheme.bodySmall?.copyWith(letterSpacing: 2),
            ),
          ),
        ],
      ),
    );
  }

  void _showDoc(BuildContext context, String title, String path) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SelectableText('仓库文件：$path\n\n完整文档见 GitHub 仓库 yingo-server/TSIG。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('好')),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final AppState state;
  final ValueChanged<int> onNavigate;
  const _Hero({required this.state, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF241C14), Color(0xFF0E0C09)],
        ),
        border: Border.all(color: TsigColors.gold.withValues(alpha: 0.35)),
      ),
      padding: const EdgeInsets.all(20),
      child: LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth > 720;
        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const BrandMark(size: 46),
                const SizedBox(width: 12),
                Text(
                  'TSIG',
                  style: kSerifTitle.copyWith(fontSize: 30, color: TsigColors.goldLight, letterSpacing: 4),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    border: Border.all(color: TsigColors.cinnabar),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text('点石成金', style: TextStyle(color: TsigColors.cinnabar, fontWeight: FontWeight.w700, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              '把一块沉默的石头，\n写成一行有温度的字。',
              style: kSerifTitle.copyWith(fontSize: wide ? 26 : 20, color: TsigColors.paper, height: 1.35),
            ),
            const SizedBox(height: 8),
            Text(
              'Transmuting Stone into Gold',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: TsigColors.goldLight.withValues(alpha: 0.85),
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                StatusPill('gfont v3–v8 + enjoy', color: TsigColors.goldLight, pulse: true),
                const StatusPill('GRBL 一等公民', color: TsigColors.jade),
                const StatusPill('TSIG-OFF 帧', color: TsigColors.gold),
                const StatusPill('全平台 Flutter', color: Color(0xFF7FA6C9)),
              ],
            ),
          ],
        );
        if (!wide) return text;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: text),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('纸短情长\n落笔成金', textAlign: TextAlign.right, style: kSerifTitle.copyWith(color: TsigColors.gold.withValues(alpha: 0.8), fontSize: 18, height: 1.5)),
                const SizedBox(height: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: TsigColors.gold, foregroundColor: TsigColors.ink),
                  onPressed: () => onNavigate(1),
                  icon: const TsigIcon(TsigIcons.pen, size: 18, color: TsigColors.ink),
                  label: const Text('进入创作台', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      constraints: const BoxConstraints(minWidth: 120),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: TsigColors.gold.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 0.5)),
          const SizedBox(height: 2),
          Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  final TsigIconSpec icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ModuleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              IconBadge(icon, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
