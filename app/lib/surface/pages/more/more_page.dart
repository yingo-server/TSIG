/// TSIG More — MD3E settings, workspace summary, docs and design system links.
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controller/workspace_controller.dart';
import '../../../domain/protocol/machine_models.dart';
import '../../view/feedback/tsig_feedback.dart';
import '../../view/foundation/tsig_buttons.dart';
import '../../view/foundation/tsig_surface.dart';
import '../../view/layout/tsig_layout.dart';
import '../../view/tokens/tsig_tokens.dart';
import '../../view/tokens/tsig_tones.dart';
import '../../view/brand/tsig_brand.dart';
import '../toolbox/tool_catalog.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  void _openTool(BuildContext context, String id) {
    final tools = buildTsigTools();
    final entry = tools.firstWhere((t) => t.id == id);
    Navigator.of(context).push(MaterialPageRoute<void>(builder: entry.builder));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final window = TsigBreakpoints.of(MediaQuery.sizeOf(context).width);
    final selected = state.selectedFont;
    return SingleChildScrollView(
      padding: TsigInsets.page(window),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TsigPageHeader(
                title: '更多与关于',
                subtitle: 'TSIG v0.1.0 · Flutter · Material 3 Expressive',
                leading: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: TsigShapes.rLg),
                  alignment: Alignment.center,
                  child: Icon(Icons.tune, size: TsigSizes.iconLg, color: scheme.onSecondaryContainer),
                ),
                actions: [
                  TsigPill('MD3E', tone: TsigTone.primary),
                  TsigPill('点石成金', tone: TsigTone.tertiary),
                ],
              ),
              TsigCard(
                variant: TsigCardVariant.tonal,
                tone: TsigTone.primary,
                padding: const EdgeInsets.all(TsigSpace.xl),
                child: Row(
                  children: [
                    const BrandMark(size: 76),
                    TsigSpace.hLg,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('TSIG · 点石成金', style: theme.textTheme.headlineSmallEmphasized),
                          TsigSpace.vXs,
                          Text('Transmuting Stone into Gold', style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onPrimaryContainer, letterSpacing: 1.2)),
                          TsigSpace.vMd,
                          Wrap(
                            spacing: TsigSpace.sm,
                            runSpacing: TsigSpace.sm,
                            children: [
                              TsigPill('v0.1.0', tone: TsigTone.primary),
                              TsigPill('Flutter', tone: TsigTone.secondary),
                              TsigPill('Android / iOS / 桌面', tone: TsigTone.tertiary),
                              TsigPill('离线优先', tone: TsigTone.neutral),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              TsigSpace.vLg,
              TsigSectionCard(
                title: '当前工作区',
                subtitle: '字体、文本与机器的即时摘要',
                trailing: TsigPill('${state.fonts.length} 字库', tone: TsigTone.primary),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TsigMetricGrid(
                      minItemWidth: 160,
                      children: [
                        TsigStatCard(label: '字库', value: '${state.fonts.length}', icon: Icons.font_download_outlined, tone: TsigTone.primary, helper: selected?.displayName ?? '未选择'),
                        TsigStatCard(label: '文本', value: '${state.text.runes.length}', unit: '字符', icon: Icons.text_fields, tone: TsigTone.secondary, helper: '${state.layout?.pages.length ?? 0} 页'),
                        TsigStatCard(label: '机器', value: state.profile.firmware.title, icon: Icons.print_outlined, tone: TsigTone.tertiary, helper: state.profile.transport.title),
                      ],
                    ),
                    TsigSpace.vMd,
                    TsigKeyValueList(
                      items: [
                        ('当前字库', selected == null ? '—' : '${selected.displayName}（${selected.font.length} 字）'),
                        ('文本摘要', '${state.text.runes.length} 字符 · ${state.layout?.pages.length ?? 0} 页 · 缺字 ${state.layout?.missing.length ?? 0}'),
                        ('机器', '${state.profile.name} · ${state.profile.firmware.title} · ${state.profile.endpoint}'),
                        ('笔控', '${state.profile.pen.kind.title} · 抬 ${state.profile.pen.upValue.toStringAsFixed(0)} / 落 ${state.profile.pen.downValue.toStringAsFixed(0)}'),
                      ],
                    ),
                    TsigSpace.vMd,
                    TsigButtonBar(children: [
                      TsigOutlinedButton(
                        label: '保存当前设置',
                        icon: Icons.save_outlined,
                        onPressed: () {
                          context.read<WorkspaceController>().persist();
                          showTsigSuccess(context, '设置已保存到本机');
                        },
                      ),
                      TsigOutlinedButton(
                        label: '恢复演示文本',
                        icon: Icons.restart_alt,
                        onPressed: () {
                          context.read<WorkspaceController>().setText('点石成金\nTransmuting Stone into Gold');
                          showTsigSnack(context, '已恢复演示文本');
                        },
                      ),
                      TsigOutlinedButton(
                        label: '恢复默认机器配置',
                        icon: Icons.settings_backup_restore,
                        onPressed: () {
                          context.read<WorkspaceController>().setProfile(const MachineProfile());
                          showTsigSnack(context, '机器配置已恢复默认');
                        },
                      ),
                    ]),
                  ],
                ),
              ),
              TsigSpace.vLg,
              TsigSectionCard(
                title: '设计系统（MD3E）',
                subtitle: '查看 TSIG 使用的 Material 3 Expressive 令牌与组件',
                child: Column(
                  children: [
                    TsigActionTile(
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: TsigShapes.rMd),
                        alignment: Alignment.center,
                        child: Icon(Icons.widgets_outlined, color: scheme.onPrimaryContainer),
                      ),
                      title: 'MD3E 组件画廊',
                      subtitle: '按钮、输入、卡片、数据展示、状态与动效',
                      onTap: () => _openTool(context, 'component-gallery'),
                    ),
                    const Divider(height: 1),
                    TsigActionTile(
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: TsigShapes.rMd),
                        alignment: Alignment.center,
                        child: Icon(Icons.palette_outlined, color: scheme.onSecondaryContainer),
                      ),
                      title: 'MD3E 色彩角色',
                      subtitle: 'ColorScheme.fromSeed(expressive) 的全部角色',
                      onTap: () => _openTool(context, 'theme-roles'),
                    ),
                    const Divider(height: 1),
                    TsigActionTile(
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: scheme.tertiaryContainer, borderRadius: TsigShapes.rMd),
                        alignment: Alignment.center,
                        child: Icon(Icons.text_format, color: scheme.onTertiaryContainer),
                      ),
                      title: 'MD3E 字阶',
                      subtitle: 'Typography.material2025 的 15 级字阶与强调变体',
                      onTap: () => _openTool(context, 'typography'),
                    ),
                    const Divider(height: 1),
                    TsigActionTile(
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: TsigShapes.rMd),
                        alignment: Alignment.center,
                        child: Icon(Icons.animation, color: scheme.onPrimaryContainer),
                      ),
                      title: 'MD3E 动效实验室',
                      subtitle: 'Springs.expressive*、LoadingIndicator、按压反馈',
                      onTap: () => _openTool(context, 'motion-lab'),
                    ),
                  ],
                ),
              ),
              TsigSpace.vLg,
              TsigSectionCard(
                title: '文档与协议',
                subtitle: '白皮书、字体格式与可信度档案',
                child: TsigListCard(
                  children: [
                    _docTile(context, '通信协议白皮书', 'docs/whitepaper/TSIG-Protocol-Whitepaper.md', Icons.article_outlined),
                    _docTile(context, 'gfont 格式规范', 'docs/whitepaper/gfont-format.md', Icons.font_download_outlined),
                    _docTile(context, '可信度与来源', 'docs/whitepaper/CREDIBILITY.md', Icons.verified_outlined),
                    _docTile(context, '功能总表', 'docs/FEATURES.md', Icons.list_alt_outlined),
                    _docTile(context, '架构设计', 'docs/ARCHITECTURE.md', Icons.account_tree_outlined),
                    _docTile(context, 'CI 反编译流程', '.github/workflows/decompile.yml', Icons.terminal),
                  ],
                ),
              ),
              TsigSpace.vLg,
              TsigSectionCard(
                title: '帮助与工具',
                child: TsigListCard(
                  children: [
                    TsigActionTile(
                      leading: const Icon(Icons.help_outline),
                      title: '常见问题',
                      subtitle: '40 条协议、机器与字库问答',
                      onTap: () => _openTool(context, 'faq'),
                    ),
                    TsigActionTile(
                      leading: const Icon(Icons.keyboard_outlined),
                      title: '键盘快捷键',
                      subtitle: '桌面端操作速查',
                      onTap: () => _openTool(context, 'shortcuts'),
                    ),
                    TsigActionTile(
                      leading: const Icon(Icons.info_outline),
                      title: '关于与协议',
                      subtitle: '可信度分级、文档索引与版本',
                      onTap: () => _openTool(context, 'about'),
                    ),
                  ],
                ),
              ),
              TsigSpace.vLg,
              TsigBanner(
                tone: TsigTone.info,
                title: '第三方图标与许可',
                message: 'Lawnicons（Apache-2.0）· Font Awesome Free（CC BY 4.0 / OFL / MIT）· Material Design Icons（Apache-2.0）· Flutter（BSD-3-Clause）。详见仓库 NOTICE。',
              ),
              TsigSpace.vXl,
              Center(child: Text('纸短情长，落笔成金。', style: theme.textTheme.titleMediumEmphasized?.copyWith(color: scheme.primary))),
              TsigSpace.vXl,
            ],
          ),
        ),
      ),
    );
  }

  Widget _docTile(BuildContext context, String title, String path, IconData icon) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title, style: Theme.of(context).textTheme.bodyLargeEmphasized),
      subtitle: SelectableText(path, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontFamily: 'monospace')),
      trailing: const Icon(Icons.content_copy, size: TsigSizes.iconSm),
      shape: const RoundedRectangleBorder(borderRadius: TsigShapes.rMd),
      onTap: () => showTsigMessageDialog(
        context,
        title: title,
        icon: icon,
        content: SelectableText('仓库文件：$path\n\n完整文档见 GitHub 仓库 yingo-server/TSIG。'),
      ),
    );
  }
}
