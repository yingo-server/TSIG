import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../core/app_state.dart';
import '../../core/protocol/machine_models.dart';
import '../../widgets/tsig_widgets.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);
    final sel = state.selectedFont;
    return Scaffold(
      appBar: AppBar(title: const Text('更多与关于')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        const BrandMark(size: 68),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('TSIG · 点石成金', style: kSerifTitle.copyWith(fontSize: 24)),
                              const SizedBox(height: 4),
                              Text('Transmuting Stone into Gold', style: theme.textTheme.bodyMedium?.copyWith(color: TsigColors.gold, letterSpacing: 1.5)),
                              const SizedBox(height: 6),
                              Text('v0.1.0 · 写字机全平台创作终端 · 包罗万象的工具箱', style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: '当前工作区',
                  icon: TsigIcons.layers,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _row(theme, '字库', '${state.fonts.length} 个，当前 ${sel?.displayName ?? '—'}（${sel?.font.length ?? 0} 字）'),
                      _row(theme, '文本', '${state.text.runes.length} 字符，${state.layout?.pages.length ?? 0} 页'),
                      _row(theme, '机器', '${state.profile.firmware.title} · ${state.profile.transport.title} · ${state.profile.endpoint}'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              context.read<AppState>().setProfile(const MachineProfile());
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('机器配置已恢复默认')));
                            },
                            child: const Text('恢复默认机器配置'),
                          ),
                          OutlinedButton(
                            onPressed: () {
                              context.read<AppState>().setText('点石成金\nTransmuting Stone into Gold');
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已恢复演示文本')));
                            },
                            child: const Text('恢复演示文本'),
                          ),
                          OutlinedButton(
                            onPressed: () => context.read<AppState>().persist(),
                            child: const Text('保存当前设置'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: '文档与可信度',
                  icon: TsigIcons.book,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _doc(theme, '通信协议白皮书', 'docs/whitepaper/TSIG-Protocol-Whitepaper.md'),
                      _doc(theme, 'gfont 格式规范', 'docs/whitepaper/gfont-format.md'),
                      _doc(theme, '可信度与来源', 'docs/whitepaper/CREDIBILITY.md'),
                      _doc(theme, '功能总表', 'docs/FEATURES.md'),
                      _doc(theme, '架构设计', 'docs/ARCHITECTURE.md'),
                      _doc(theme, 'CI 反编译工作流', '.github/workflows/decompile.yml'),
                      const SizedBox(height: 8),
                      Text(
                        '第三方图标：Lawnicons（Apache-2.0）、Font Awesome Free（CC BY 4.0 / OFL / MIT）、Material Design Icons（Apache-2.0）。',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: '快速开始',
                  icon: TsigIcons.play,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('1. 在「创作台」输入文字、选择字库并调整页面；', style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 4),
                      Text('2. 在「字库工坊」检查缺字并查看字形；', style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 4),
                      Text('3. 在「机器」选择 Mock 或连接真实 GRBL，点击开始书写；', style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 4),
                      Text('4. 在「工具箱」使用纸张库、G-code 分析器、单位换算等工具。', style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Text('纸短情长，落笔成金。', style: kSerifTitle.copyWith(color: TsigColors.gold, fontSize: 18)),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(ThemeData theme, String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 64, child: Text(k, style: theme.textTheme.bodySmall)),
          Expanded(child: Text(v, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }

  Widget _doc(ThemeData theme, String title, String path) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 3),
            child: Icon(Icons.description_outlined, size: 16, color: TsigColors.gold),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                SelectableText(path, style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
