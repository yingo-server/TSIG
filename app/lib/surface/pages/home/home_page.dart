/// TSIG home dashboard — MD3E overview, studio snapshot and module launcher.
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controller/workspace_controller.dart';
import '../../../domain/protocol/machine_models.dart';
import '../../view/data/tsig_data.dart';
import '../../view/foundation/tsig_buttons.dart';
import '../../../domain/machine/device_service.dart';
import '../../view/foundation/tsig_surface.dart';
import '../../view/layout/tsig_layout.dart';
import '../../view/tokens/tsig_tokens.dart';
import '../../view/tokens/tsig_tones.dart';
import '../studio/page_preview.dart';
import '../toolbox/tool_catalog.dart';
import '../toolbox/tool_registry.dart';
import '../../view/brand/tsig_brand.dart';

class HomePage extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const HomePage({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final window = TsigBreakpoints.of(MediaQuery.sizeOf(context).width);
    final selected = state.selectedFont;
    final layout = state.layout;
    final path = state.toolpath;
    final tools = buildTsigTools();
    return SingleChildScrollView(
      padding: TsigInsets.page(window),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: TsigSizes.contentMax),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Hero(state: state, onNavigate: onNavigate),
              TsigSpace.vXl,
              TsigMetricGrid(
                minItemWidth: 160,
                children: [
                  TsigStatCard(label: '已加载字库', value: '${state.fonts.length}', icon: Icons.font_download_outlined, tone: TsigTone.primary, helper: selected == null ? '尚未选择字体' : selected.displayName),
                  TsigStatCard(label: '当前字形', value: '${selected?.font.length ?? 0}', icon: Icons.text_fields, tone: TsigTone.secondary, helper: selected == null ? '—' : '${selected.format.toUpperCase()} · v${selected.font.meta.version}'),
                  TsigStatCard(label: '排入字形', value: '${layout?.glyphCount ?? 0}', icon: Icons.layers_outlined, tone: TsigTone.tertiary, helper: '${layout?.pages.length ?? 0} 页'),
                  TsigStatCard(label: '走笔长度', value: path == null ? '0' : path.drawLengthMm.toStringAsFixed(0), unit: 'mm', icon: Icons.draw_outlined, tone: TsigTone.primary, helper: path == null ? '等待排版' : '空走 ${path.travelLengthMm.toStringAsFixed(0)} mm'),
                  TsigStatCard(label: '预计时间', value: path == null ? '0' : path.estimateSeconds(state.profile).toStringAsFixed(0), unit: 's', icon: Icons.timer_outlined, tone: TsigTone.secondary, helper: '按 ${state.profile.drawFeed.toStringAsFixed(0)} mm/min'),
                  TsigStatCard(label: '缺字', value: '${layout?.missing.length ?? 0}', icon: Icons.warning_amber_rounded, tone: (layout?.missing.isEmpty ?? true) ? TsigTone.tertiary : TsigTone.danger, helper: (layout?.missing.isEmpty ?? true) ? '当前文本完整' : '到字库工坊查看'),
                ],
              ),
              TsigSpace.vXl,
              _QuickActions(state: state, onNavigate: onNavigate),
              TsigSpace.vXl,
              TsigResponsiveBuilder(
                builder: (context, size) {
                  final wide = size == TsigWindowSize.expanded || size == TsigWindowSize.large || size == TsigWindowSize.extraLarge;
                  final preview = _StudioSnapshot(state: state, onNavigate: onNavigate);
                  final status = _SystemSnapshot(state: state, onNavigate: onNavigate);
                  if (!wide) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [preview, TsigSpace.vLg, status],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: preview),
                      TsigSpace.hLg,
                      Expanded(flex: 5, child: status),
                    ],
                  );
                },
              ),
              TsigSpace.vXl,
              Row(
                children: [
                  Expanded(child: Text('工坊与工具', style: theme.textTheme.titleLargeEmphasized)),
                  Text('${tools.length} 件工具 · 包罗万象', style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
              TsigSpace.vMd,
              LayoutBuilder(builder: (context, c) {
                final cols = c.maxWidth >= 1180 ? 4 : (c.maxWidth >= 800 ? 3 : (c.maxWidth >= 520 ? 2 : 1));
                final modules = <_ModuleSpec>[
                  const _ModuleSpec('创作台', '排版 · 预览 · 书写', Icons.brush_outlined, TsigTone.primary, 1),
                  const _ModuleSpec('字库工坊', 'gfont 解析 · 体检 · 字形', Icons.font_download_outlined, TsigTone.tertiary, 2),
                  const _ModuleSpec('机器控制', 'GRBL 兼容层 · 控制台', Icons.print_outlined, TsigTone.secondary, 3),
                  const _ModuleSpec('工具箱', '28 件工具 · MD3E 画廊', Icons.handyman_outlined, TsigTone.primary, 4),
                  const _ModuleSpec('模板与文案', '53 个模板 · 春联 / 信札', Icons.dashboard_customize_outlined, TsigTone.tertiary, -1),
                  const _ModuleSpec('G-code 分析', '统计 · 轨迹 · 时间估算', Icons.analytics_outlined, TsigTone.secondary, -1),
                  const _ModuleSpec('字库体检', '缺字 · 空字形 · 警告', Icons.monitor_heart_outlined, TsigTone.primary, -1),
                  const _ModuleSpec('MD3E 组件画廊', 'Material 3 Expressive', Icons.widgets_outlined, TsigTone.tertiary, -1),
                ];
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: modules.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: TsigSpace.md,
                    crossAxisSpacing: TsigSpace.md,
                    childAspectRatio: cols == 1 ? 4.0 : (cols == 2 ? 2.35 : 2.0),
                  ),
                  itemBuilder: (context, i) => _ModuleCard(
                    spec: modules[i],
                    onTap: () {
                      final target = modules[i].navIndex;
                      if (target >= 0) {
                        onNavigate(target);
                      } else {
                        final tool = tools.firstWhere(
                          (t) => t.title == modules[i].title,
                          orElse: () => tools.firstWhere((t) => t.id == 'templates'),
                        );
                        Navigator.of(context).push(MaterialPageRoute<void>(builder: tool.builder));
                      }
                    },
                  ),
                );
              }),
              TsigSpace.vXl,
              _WorkflowCard(onNavigate: onNavigate),
              TsigSpace.vXl,
              Row(
                children: [
                  Expanded(child: Text('推荐工具', style: theme.textTheme.titleLargeEmphasized)),
                  TextButton(onPressed: () => onNavigate(4), child: const Text('查看全部')),
                ],
              ),
              TsigSpace.vSm,
              TsigListCard(
                children: [
                  for (final entry in tools.take(5))
                    ListTile(
                      leading: Icon(entry.icon, color: TsigTones.of(context, entry.tone).accent),
                      title: Text(entry.title, style: theme.textTheme.titleSmallEmphasized),
                      subtitle: Text(entry.subtitle, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                      trailing: const Icon(Icons.chevron_right),
                      shape: const RoundedRectangleBorder(borderRadius: TsigShapes.rMd),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: entry.builder)),
                    ),
                ],
              ),
              TsigSpace.vXxl,
              Center(
                child: Column(
                  children: [
                    const BrandMark(size: 44),
                    TsigSpace.vSm,
                    Text('TSIG · 点石成金 · Transmuting Stone into Gold', style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant, letterSpacing: 1.1)),
                    TsigSpace.vXs,
                    Text('纸短情长，落笔成金。', style: theme.textTheme.bodyMedium?.copyWith(color: scheme.primary)),
                  ],
                ),
              ),
              TsigSpace.vXl,
            ],
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final WorkspaceController state;
  final ValueChanged<int> onNavigate;
  const _Hero({required this.state, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final wide = MediaQuery.sizeOf(context).width >= 840;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: TsigSpace.sm, vertical: TsigSpace.xs),
              decoration: BoxDecoration(color: scheme.tertiaryContainer, borderRadius: TsigShapes.rPill),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome, size: TsigSizes.iconXs, color: scheme.onTertiaryContainer),
                  TsigSpace.hXs,
                  Text('TSIG v0.1.0 · MD3E', style: theme.textTheme.labelSmall?.copyWith(color: scheme.onTertiaryContainer)),
                ],
              ),
            ),
            TsigSpace.hSm,
            Container(
              padding: const EdgeInsets.symmetric(horizontal: TsigSpace.sm, vertical: TsigSpace.xs),
              decoration: BoxDecoration(
                border: Border.all(color: scheme.outlineVariant),
                borderRadius: TsigShapes.rPill,
              ),
              child: Text('点石成金', style: theme.textTheme.labelSmall),
            ),
          ],
        ),
        TsigSpace.vLg,
        Text(
          '把一块沉默的石头，\n写成一行有温度的字。',
          style: theme.textTheme.displaySmallEmphasized?.copyWith(height: 1.18),
        ),
        TsigSpace.vMd,
        Text(
          '写字机全平台创作终端 · gfont 字库工坊 · GRBL 一等公民兼容层 · 包罗万象的工具箱',
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
        ),
        TsigSpace.vLg,
        Wrap(
          spacing: TsigSpace.sm,
          runSpacing: TsigSpace.sm,
          children: [
            FilledButton.icon(
              onPressed: () => onNavigate(1),
              icon: const Icon(Icons.brush_outlined),
              label: const Text('进入创作台'),
            ),
            OutlinedButton.icon(
              onPressed: () => onNavigate(3),
              icon: const Icon(Icons.print_outlined),
              label: Text('连接 ${state.profile.firmware.title}'),
            ),
            TextButton.icon(
              onPressed: () => onNavigate(4),
              icon: const Icon(Icons.handyman_outlined),
              label: Text('打开 ${buildTsigTools().length} 件工具'),
            ),
          ],
        ),
      ],
    );
    return Container(
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: TsigShapes.rXl,
      ),
      padding: EdgeInsets.all(wide ? TsigSpace.xxl : TsigSpace.lg),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: content),
                TsigSpace.hXl,
                _HeroBadge(),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [content, TsigSpace.vLg, const Align(alignment: Alignment.centerRight, child: _HeroBadge())],
            ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: 160,
      padding: const EdgeInsets.all(TsigSpace.lg),
      decoration: BoxDecoration(color: scheme.surface.withValues(alpha: 0.6), borderRadius: TsigShapes.rXl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome, color: scheme.primary, size: TsigSizes.iconLg),
          TsigSpace.vSm,
          Text('Transmuting\nStone into Gold', style: theme.textTheme.titleSmallEmphasized?.copyWith(height: 1.2)),
          TsigSpace.vXs,
          Text('纸短情长\n落笔成金', style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4)),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final WorkspaceController state;
  final ValueChanged<int> onNavigate;
  const _QuickActions({required this.state, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final tools = buildTsigTools();
    final device = state.device;
    return TsigSectionCard(
      title: '快速操作',
      subtitle: '常用入口与当前状态',
      trailing: ListenableBuilder(
        listenable: device,
        builder: (context, _) => TsigPill(device.phaseLabel, tone: device.isReady ? TsigTone.tertiary : TsigTone.neutral),
      ),
      child: Wrap(
        spacing: TsigSpace.sm,
        runSpacing: TsigSpace.sm,
        children: [
          TsigFilledButton(label: '继续创作', icon: Icons.brush_outlined, tonal: true, onPressed: () => onNavigate(1)),
          TsigOutlinedButton(label: '字库工坊', icon: Icons.font_download_outlined, onPressed: () => onNavigate(2)),
          TsigOutlinedButton(label: '机器控制', icon: Icons.print_outlined, onPressed: () => onNavigate(3)),
          TsigOutlinedButton(label: '打开工具箱', icon: Icons.handyman_outlined, onPressed: () => onNavigate(4)),
          TsigOutlinedButton(
            label: '模板与文案',
            icon: Icons.dashboard_customize_outlined,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: tools.firstWhere((t) => t.id == 'templates').builder)),
          ),
          TsigOutlinedButton(
            label: 'MD3E 画廊',
            icon: Icons.widgets_outlined,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: tools.firstWhere((t) => t.id == 'component-gallery').builder)),
          ),
        ],
      ),
    );
  }
}

class _StudioSnapshot extends StatelessWidget {
  final WorkspaceController state;
  final ValueChanged<int> onNavigate;
  const _StudioSnapshot({required this.state, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final layout = state.layout;
    return TsigSectionCard(
      title: '创作台快照',
      subtitle: state.selectedFont == null ? '尚未选择字体' : '${state.selectedFont!.displayName} · ${state.text.runes.length} 字符',
      trailing: TextButton(onPressed: () => onNavigate(1), child: const Text('打开')),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (layout == null || layout.pages.isEmpty || layout.glyphCount == 0)
            const TsigEmptyState(
              compact: true,
              icon: Icons.brush_outlined,
              title: '还没有排版内容',
              body: '到创作台输入文字，预览会出现在这里。',
            )
          else
            ClipRRect(
              borderRadius: TsigShapes.rMd,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: PagePreview(result: layout, showGrid: true, showTravel: true, showMargins: false),
              ),
            ),
          TsigSpace.vMd,
          Wrap(
            spacing: TsigSpace.sm,
            runSpacing: TsigSpace.sm,
            children: [
              TsigPill('${layout?.pages.length ?? 0} 页', tone: TsigTone.primary),
              TsigPill('${layout?.glyphCount ?? 0} 字形', tone: TsigTone.secondary),
              if ((layout?.missing.length ?? 0) > 0) TsigPill('缺 ${layout!.missing.length} 字', tone: TsigTone.danger),
              TsigPill('${state.profile.firmware.title}', tone: TsigTone.tertiary),
            ],
          ),
        ],
      ),
    );
  }
}

class _SystemSnapshot extends StatelessWidget {
  final WorkspaceController state;
  final ValueChanged<int> onNavigate;
  const _SystemSnapshot({required this.state, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final path = state.toolpath;
    return TsigSectionCard(
      title: '机器与固件',
      subtitle: '${state.profile.name} · ${state.profile.endpoint}',
      trailing: TsigPill(state.profile.transport.title, tone: TsigTone.neutral),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListenableBuilder(
            listenable: state.device,
            builder: (context, _) {
              final d = state.device;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TsigKeyValueList(
                    items: [
                      ('状态', d.phaseLabel),
                      ('机器状态', d.machineState),
                      ('位置', 'X ${d.posX.toStringAsFixed(1)} · Y ${d.posY.toStringAsFixed(1)}'),
                      ('ACK 速率', '${d.ackRate.toStringAsFixed(1)} 行/秒'),
                      ('夹持/预算', '${d.budget} B'),
                    ],
                  ),
                  TsigSpace.vMd,
                  TsigProgressRow(
                    label: d.jobTotal == 0 ? '尚无作业' : '作业进度',
                    value: d.jobTotal == 0 ? null : d.jobProgress,
                    trailing: '${d.jobAcked}/${d.jobTotal}',
                    indeterminate: d.jobTotal == 0,
                  ),
                ],
              );
            },
          ),
          TsigSpace.vMd,
          TsigButtonBar(
            children: [
              TsigOutlinedButton(label: '机器页', icon: Icons.print_outlined, onPressed: () => onNavigate(3)),
              if (path != null)
                TsigFilledButton(
                  label: state.device.isReady ? '开始书写' : '连接机器',
                  icon: state.device.isReady ? Icons.play_arrow : Icons.link,
                  tonal: !state.device.isReady,
                  onPressed: () {
                    if (!state.device.isReady) {
                      onNavigate(3);
                    } else {
                      state.startJob();
                    }
                  },
                ),
            ],
          ),
          TsigSpace.vMd,
          Text(
            '当前流控：${state.profile.firmware == FirmwareFamily.grbl ? 'GRBL 字符计数 · 127 字节预算' : '逐行 ACK'}',
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _ModuleSpec {
  final String title;
  final String subtitle;
  final IconData icon;
  final TsigTone tone;
  final int navIndex;
  const _ModuleSpec(this.title, this.subtitle, this.icon, this.tone, this.navIndex);
}

class _ModuleCard extends StatelessWidget {
  final _ModuleSpec spec;
  final VoidCallback onTap;
  const _ModuleCard({required this.spec, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final roles = TsigTones.of(context, spec.tone);
    return TsigCard(
      onTap: onTap,
      padding: const EdgeInsets.all(TsigSpace.md),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: roles.container, borderRadius: TsigShapes.rMd),
            alignment: Alignment.center,
            child: Icon(spec.icon, size: TsigSizes.iconMd, color: roles.onContainer),
          ),
          TsigSpace.hMd,
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(spec.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmallEmphasized),
                TsigSpace.vXxs,
                Text(spec.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.3)),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: scheme.onSurfaceVariant, size: TsigSizes.iconMd),
        ],
      ),
    );
  }
}

class _WorkflowCard extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const _WorkflowCard({required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TsigSectionCard(
      title: '三步开始',
      subtitle: '没有机器也能用 Mock 模拟器跑通整条链路',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigStepBar(
            steps: const ['导入 / 选择字库', '创作台排版预览', '连接机器开始书写'],
            current: 1,
            onStepTap: (i) => onNavigate(i == 2 ? 3 : (i == 1 ? 1 : 2)),
          ),
          TsigSpace.vMd,
          TsigTimeline(
            items: const [
              TsigTimelineItem(title: 'gfont / tfont', subtitle: '导入字体，检查缺字与字形', tone: TsigTone.primary),
              TsigTimelineItem(title: '排版与路径', subtitle: '字号 / 行距 / 抖动 / 页面 / 笔画排序', tone: TsigTone.secondary),
              TsigTimelineItem(title: '流式发送', subtitle: 'GRBL 字符计数 · 检查点 · 暂停恢复', tone: TsigTone.tertiary),
            ],
          ),
          TsigSpace.vSm,
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: () => onNavigate(1),
              icon: const Icon(Icons.play_arrow),
              label: const Text('从创作台开始'),
            ),
          ),
        ],
      ),
    );
  }
}
