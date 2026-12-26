/// TSIG 工作台 — 紧凑工具型首页（无营销文案、无大横幅）。
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controller/workspace_controller.dart';
import '../../types.dart';
import '../../view/tokens/tsig_tokens.dart';
import '../../view/tokens/tsig_tones.dart';
import '../toolbox/tool_catalog.dart';
import '../toolbox/tool_registry.dart';

class HomePage extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const HomePage({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tools = buildTsigTools();
    final layout = state.layout;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(TsigSpace.md, TsigSpace.sm, TsigSpace.md, TsigSpace.xl),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: TsigSizes.contentMax),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 快捷入口：固定 4 列，标签不超过 4 字。
              Row(
                children: [
                  Expanded(child: _QuickTile(label: '创作台', icon: Icons.brush_outlined, onTap: () => onNavigate(1))),
                  const SizedBox(width: 8),
                  Expanded(child: _QuickTile(label: '字库', icon: Icons.font_download_outlined, onTap: () => onNavigate(2))),
                  const SizedBox(width: 8),
                  Expanded(child: _QuickTile(label: '机器', icon: Icons.print_outlined, onTap: () => onNavigate(3))),
                  const SizedBox(width: 8),
                  Expanded(child: _QuickTile(label: '工具箱', icon: Icons.handyman_outlined, onTap: () => onNavigate(4))),
                ],
              ),
              TsigSpace.vMd,
              // 状态指标：紧凑数字条。
              Row(
                children: [
                  Expanded(child: _Metric(label: '字库', value: '${state.fonts.length}')),
                  const SizedBox(width: 8),
                  Expanded(child: _Metric(label: '字符', value: '${state.text.runes.length}')),
                  const SizedBox(width: 8),
                  Expanded(child: _Metric(label: '页数', value: '${layout?.pages.length ?? 0}')),
                  const SizedBox(width: 8),
                  Expanded(child: _Metric(label: '工具', value: '${tools.length}')),
                ],
              ),
              TsigSpace.vLg,
              _SectionTitle(title: '工作区', action: '打开', onAction: () => onNavigate(1)),
              TsigSpace.vSm,
              _WorkspaceCard(state: state, onOpen: () => onNavigate(1)),
              TsigSpace.vLg,
              _SectionTitle(title: '设备', action: '连接', onAction: () => onNavigate(3)),
              TsigSpace.vSm,
              _DeviceCard(state: state, onConnect: () => onNavigate(3)),
              TsigSpace.vLg,
              _SectionTitle(title: '常用工具', action: '全部', onAction: () => onNavigate(4)),
              TsigSpace.vSm,
              Container(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < 4; i++) ...[
                      if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
                      _ToolRow(
                        label: const ['字库体检', '代码分析', '时间估算', '单位换算'][i],
                        entry: tools.firstWhere((t) => t.id == const ['font-health', 'gcode-analyzer', 'time-estimator', 'unit'][i]),
                      ),
                    ],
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

class _QuickTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _QuickTile({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: scheme.primary),
              const SizedBox(height: 4),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 2),
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMediumEmphasized),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String action;
  final VoidCallback onAction;
  const _SectionTitle({required this.title, required this.action, required this.onAction});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: Text(title, style: theme.textTheme.titleSmallEmphasized)),
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
            minimumSize: const Size(0, 32),
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          child: Text(action),
        ),
      ],
    );
  }
}

class _WorkspaceCard extends StatelessWidget {
  final WorkspaceController state;
  final VoidCallback onOpen;
  const _WorkspaceCard({required this.state, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final layout = state.layout;
    final path = state.toolpath;
    final preview = state.text.replaceAll('\n', ' / ');
    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      state.selectedFont?.displayName ?? '未选字体',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmallEmphasized,
                    ),
                  ),
                  const Icon(Icons.chevron_right, size: 18),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                preview.isEmpty ? '输入文字' : preview,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  _InlineStat(label: '字形', value: '${layout?.glyphCount ?? 0}'),
                  _InlineStat(label: '页数', value: '${layout?.pages.length ?? 0}'),
                  _InlineStat(label: '走笔', value: '${path?.drawLengthMm.toStringAsFixed(0) ?? 0} mm'),
                  _InlineStat(label: '缺字', value: '${layout?.missing.length ?? 0}'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InlineStat extends StatelessWidget {
  final String label;
  final String value;
  const _InlineStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RichText(
      text: TextSpan(
        style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        children: [
          TextSpan(text: '$label '),
          TextSpan(text: value, style: TextStyle(color: theme.colorScheme.onSurface, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  final WorkspaceController state;
  final VoidCallback onConnect;
  const _DeviceCard({required this.state, required this.onConnect});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListenableBuilder(
      listenable: state.device,
      builder: (context, _) {
        final device = state.device;
        final stateValue = switch (device.phase) {
          DevicePhase.ready => TsigState.success,
          DevicePhase.running => TsigState.running,
          DevicePhase.paused => TsigState.warning,
          DevicePhase.error => TsigState.error,
          _ => TsigState.offline,
        };
        return Material(
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onConnect,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: TsigTones.of(context, stateValue.tone).accent, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(device.phaseLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmallEmphasized),
                        Text(
                          '${state.profile.firmware.title} · ${state.profile.endpoint}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, size: 18),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ToolRow extends StatelessWidget {
  final String label;
  final TsigToolEntry entry;
  const _ToolRow({required this.label, required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: entry.builder)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(
          children: [
            Icon(entry.icon, size: 18, color: scheme.onSurfaceVariant),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            const Icon(Icons.chevron_right, size: 18),
          ],
        ),
      ),
    );
  }
}
