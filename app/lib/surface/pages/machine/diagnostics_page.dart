/// Machine diagnostics — connection health, protocol checks and suggestions.
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controller/workspace_controller.dart';
import '../../../domain/machine/device_service.dart';
import '../../../domain/protocol/machine_models.dart';
import '../../view/charts/tsig_charts.dart';
import '../../view/charts/tsig_charts_extra.dart';
import '../../view/data/tsig_data.dart';
import '../../view/feedback/tsig_feedback.dart';
import '../../view/foundation/tsig_buttons.dart';
import '../../view/components/tsig_advanced.dart';
import '../../view/foundation/tsig_surface.dart';
import '../../view/layout/tsig_layout.dart';
import '../../view/tokens/tsig_tokens.dart';
import '../../view/tokens/tsig_tones.dart';

class DiagnosticsPage extends StatelessWidget {
  const DiagnosticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final device = state.device;
    return ListenableBuilder(
      listenable: device,
      builder: (context, _) {
        final profile = state.profile;
        final caps = device.capabilities ?? device.dialect.capabilities;
        return TsigPageScaffold(
          title: '机器诊断',
          subtitle: '${profile.name} · ${profile.firmware.title} · ${profile.endpoint}',
          actions: [
            TsigTextButton(
              label: '重新检测',
              icon: Icons.refresh,
              onPressed: () => showTsigSnack(context, '诊断已刷新（本地状态）'),
            ),
          ],
          body: SingleChildScrollView(
            padding: TsigInsets.page(TsigBreakpoints.of(MediaQuery.sizeOf(context).width)),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1160),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _healthHeader(context, device, caps, profile),
                    TsigSpace.vLg,
                    TsigMetricGrid(
                      minItemWidth: 170,
                      children: [
                        TsigStatCard(
                          label: '连接状态',
                          value: device.phaseLabel,
                          icon: Icons.link,
                          tone: device.isReady ? TsigTone.tertiary : TsigTone.neutral,
                          helper: device.statusLine,
                        ),
                        TsigStatCard(
                          label: '字符预算',
                          value: '${device.budget}',
                          unit: 'B',
                          icon: Icons.memory,
                          tone: TsigTone.primary,
                          helper: 'RX ${caps.rxBufferBytes} B · 保留 1 B',
                        ),
                        TsigStatCard(
                          label: 'ACK 速率',
                          value: device.ackRate.toStringAsFixed(1),
                          unit: '行/秒',
                          icon: Icons.speed,
                          tone: TsigTone.secondary,
                          helper: '重发 ${device.retries} 次',
                        ),
                        TsigStatCard(
                          label: '当前坐标',
                          value: '${device.posX.toStringAsFixed(1)}, ${device.posY.toStringAsFixed(1)}',
                          unit: 'mm',
                          icon: Icons.my_location,
                          tone: TsigTone.tertiary,
                          helper: 'Z ${device.posZ.toStringAsFixed(2)} mm',
                        ),
                        TsigStatCard(
                          label: '最近 RTT',
                          value: device.lastRttMs.toStringAsFixed(1),
                          unit: 'ms',
                          icon: Icons.timer_outlined,
                          tone: TsigTone.neutral,
                          helper: '作业 ${device.jobAcked}/${device.jobTotal}',
                        ),
                        TsigStatCard(
                          label: '最近错误',
                          value: device.lastError == null ? '无' : '有',
                          icon: Icons.report_problem_outlined,
                          tone: device.lastError == null ? TsigTone.tertiary : TsigTone.danger,
                          helper: device.lastError ?? '链路与协议状态正常',
                        ),
                      ],
                    ),
                    TsigSpace.vLg,
                    TsigResponsiveBuilder(
                      builder: (context, size) {
                        final wide = size == TsigWindowSize.expanded || size == TsigWindowSize.large || size == TsigWindowSize.extraLarge;
                        final checks = _ChecksCard(device: device, caps: caps, profile: profile);
                        final tips = _SuggestionsCard(device: device, profile: profile);
                        if (!wide) {
                          return Column(children: [checks, TsigSpace.vLg, tips]);
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 7, child: checks),
                            TsigSpace.hLg,
                            Expanded(flex: 5, child: tips),
                          ],
                        );
                      },
                    ),
                    TsigSpace.vLg,
                    _TimingCard(device: device, profile: profile),
                    TsigSpace.vLg,
                    _RecentLogsCard(device: device),
                    TsigSpace.vLg,
                    TsigSectionCard(
                      title: '诊断报告',
                      subtitle: '复制给技术支持或写入工单',
                      trailing: TsigOutlinedButton(
                        label: '复制报告',
                        icon: Icons.content_copy,
                        size: TsigButtonSize.small,
                        onPressed: () {
                          final report = _report(device, profile, caps);
                          showTsigMessageDialog(
                            context,
                            title: '诊断报告',
                            icon: Icons.description_outlined,
                            content: SelectableText(report, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
                          );
                        },
                      ),
                      child: TsigKeyValueList(
                        labelWidth: 100,
                        items: [
                          ('机器', profile.name),
                          ('固件', profile.firmware.title),
                          ('传输', '${profile.transport.title} · ${profile.endpoint}'),
                          ('流控', caps.characterCounting ? 'GRBL 字符计数（127 B 预算）' : caps.ebbPacing ? 'EBB 应答节流' : '逐行 ACK'),
                          ('状态', '${device.phaseLabel} · ${device.machineState}'),
                          ('预算', '${device.budget} B / ${caps.rxBufferBytes} B'),
                          ('摘要', 'https://github.com/yingo-server/TSIG'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _report(DeviceService device, MachineProfile profile, MachineCapabilities caps) {
    final buf = StringBuffer()
      ..writeln('TSIG 诊断报告 v1')
      ..writeln('时间: ${DateTime.now().toIso8601String()}')
      ..writeln('机器: ${profile.name} / ${profile.firmware.title} / ${profile.transport.title}')
      ..writeln('端点: ${profile.endpoint}')
      ..writeln('阶段: ${device.phaseLabel} / ${device.machineState}')
      ..writeln('坐标: X ${device.posX} Y ${device.posY} Z ${device.posZ}')
      ..writeln('预算: ${device.budget} / ${caps.rxBufferBytes} B')
      ..writeln('速率: ${device.ackRate.toStringAsFixed(2)} 行/秒 · 重发 ${device.retries}')
      ..writeln('流控: characterCounting=${caps.characterCounting} resendByLine=${caps.resendByLine} ebbPacing=${caps.ebbPacing}')
      ..writeln('作业: ${device.jobAcked}/${device.jobTotal}')
      ..writeln('错误: ${device.lastError ?? '无'}');
    return buf.toString();
  }

  Widget _healthHeader(BuildContext context, DeviceService device, MachineCapabilities caps, MachineProfile profile) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ok = device.isReady && device.lastError == null;
    final roles = TsigTones.of(context, ok ? TsigTone.tertiary : (device.lastError != null ? TsigTone.danger : TsigTone.warning));
    return Container(
      padding: const EdgeInsets.all(TsigSpace.xl),
      decoration: BoxDecoration(color: roles.container, borderRadius: TsigShapes.rXl),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(color: roles.accent, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Icon(ok ? Icons.verified_outlined : Icons.build_outlined, size: 36, color: roles.onAccent),
          ),
          TsigSpace.hLg,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  ok ? '链路健康' : (device.lastError != null ? '发现异常，请查看下方建议' : '等待连接'),
                  style: theme.textTheme.headlineSmallEmphasized?.copyWith(color: roles.onContainer),
                ),
                TsigSpace.vXs,
                Text(
                  ok
                      ? '${profile.firmware.title} 握手完成 · 流控 ${caps.characterCounting ? '字符计数' : caps.ebbPacing ? 'EBB 节流' : '逐行 ACK'}'
                      : (device.lastError ?? '请到机器页连接设备，或使用 Mock 模拟器体验完整链路。'),
                  style: theme.textTheme.bodyMedium?.copyWith(color: roles.onContainer),
                ),
                TsigSpace.vMd,
                Wrap(
                  spacing: TsigSpace.sm,
                  runSpacing: TsigSpace.sm,
                  children: [
                    TsigPill(device.phaseLabel, tone: ok ? TsigTone.tertiary : TsigTone.warning),
                    TsigPill('预算 ${device.budget} B', tone: TsigTone.primary),
                    TsigPill('速率 ${device.ackRate.toStringAsFixed(1)} 行/s', tone: TsigTone.secondary),
                    if (device.retries > 0) TsigPill('重发 ${device.retries}', tone: TsigTone.warning),
                  ],
                ),
              ],
            ),
          ),
          if (!device.isReady)
            FilledButton.icon(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('返回连接'),
            ),
        ],
      ),
    );
  }
}

class _ChecksCard extends StatelessWidget {
  final DeviceService device;
  final MachineCapabilities caps;
  final MachineProfile profile;

  const _ChecksCard({required this.device, required this.caps, required this.profile});

  @override
  Widget build(BuildContext context) {
    final checks = <(String, bool, String, IconData)>[
      ('连接建立', device.isReady, device.isReady ? '设备已就绪' : '尚未连接', Icons.link),
      ('握手 & 方言', device.isReady, profile.firmware.title, Icons.memory),
      ('流控可用', caps.characterCounting || caps.resendByLine || caps.ebbPacing, caps.characterCounting ? '127 字节字符计数' : (caps.ebbPacing ? 'EBB 应答节流' : '逐行 ok'), Icons.speed),
      ('坐标汇报', device.isReady, 'X ${device.posX.toStringAsFixed(2)} · Y ${device.posY.toStringAsFixed(2)}', Icons.my_location),
      ('笔控能力', true, profile.pen.kind.title, Icons.edit_outlined),
      ('状态查询', caps.characterCounting || caps.ebbPacing || caps.resendByLine, device.machineState, Icons.manage_search),
      ('错误状态', device.lastError == null, device.lastError ?? '无错误', Icons.report_problem_outlined),
      ('作业进度', device.jobTotal == 0 || device.jobProgress >= 0, '${device.jobAcked} / ${device.jobTotal}', Icons.playlist_play),
    ];
    return TsigSectionCard(
      title: '自检项',
      subtitle: '连接、握手、流控、坐标与笔控',
      trailing: TsigPill(
        '${checks.where((c) => c.$2).length}/${checks.length} 通过',
        tone: checks.every((c) => c.$2) ? TsigTone.tertiary : TsigTone.warning,
      ),
      child: TsigListCard(
        children: [
          for (final c in checks)
            ListTile(
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: TsigTones.of(context, c.$2 ? TsigTone.tertiary : TsigTone.warning).container,
                  borderRadius: TsigShapes.rMd,
                ),
                alignment: Alignment.center,
                child: Icon(c.$2 ? Icons.check : Icons.priority_high, size: TsigSizes.iconSm, color: TsigTones.of(context, c.$2 ? TsigTone.tertiary : TsigTone.warning).onContainer),
              ),
              title: Text(c.$1, style: Theme.of(context).textTheme.bodyLargeEmphasized),
              subtitle: Text(c.$3, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              trailing: Icon(c.$4, color: Theme.of(context).colorScheme.onSurfaceVariant, size: TsigSizes.iconSm),
            ),
        ],
      ),
    );
  }
}

class _SuggestionsCard extends StatelessWidget {
  final DeviceService device;
  final MachineProfile profile;

  const _SuggestionsCard({required this.device, required this.profile});

  @override
  Widget build(BuildContext context) {
    final suggestions = <(String, String, TsigTone)>[];
    if (!device.isReady) {
      suggestions.add(('先连接设备', '到机器页选择传输方式并连接；没有硬件时用 Mock 模拟器。', TsigTone.info));
    }
    if (device.lastError != null) {
      suggestions.add(('处理最近错误', device.lastError!, TsigTone.danger));
    }
    if (device.retries > 0) {
      suggestions.add(('出现重发', '降低进给或检查线缆；重发说明确认超时或固件报错。', TsigTone.warning));
    }
    if (device.budget <= 8 && device.jobTotal > 0 && device.jobAcked < device.jobTotal) {
      suggestions.add(('预算偏低', '预算仍有 8 字节以下，发送器会等待 ok 归还。若长时间不增长，检查固件状态。', TsigTone.warning));
    }
    if (profile.transport == TransportKind.serial) {
      suggestions.add(('串口建议', '波特率以固件为准（GRBL 默认 115200）；长线请使用屏蔽线并共地。', TsigTone.info));
    }
    if (profile.transport == TransportKind.websocket || profile.transport == TransportKind.tcp) {
      suggestions.add(('网络传输', '确认主机与端口可达、防火墙允许；Wi-Fi 不稳定时延时会增加 RTT。', TsigTone.info));
    }
    if (profile.firmware == FirmwareFamily.raw) {
      suggestions.add(('Raw 方言', 'Raw 方言没有内置协议，适用于自定义板；请确认其命令格式。', TsigTone.warning));
    }
    if (suggestions.isEmpty) {
      suggestions.add(('状态良好', '握手、流控与坐标汇报均正常；可以开始书写。', TsigTone.success));
    }
    final theme = Theme.of(context);
    return TsigSectionCard(
      title: '建议',
      subtitle: '${suggestions.length} 条诊断建议',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < suggestions.length; i++) ...[
            if (i > 0) TsigSpace.vSm,
            TsigNotice(title: suggestions[i].$1, message: suggestions[i].$2, tone: suggestions[i].$3),
          ],
          TsigSpace.vMd,
          Text(
            '诊断只读取当前会话状态，不会发送任何命令。',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _TimingCard extends StatelessWidget {
  final DeviceService device;
  final MachineProfile profile;

  const _TimingCard({required this.device, required this.profile});

  @override
  Widget build(BuildContext context) {
    final capRate = device.ackRate <= 0 ? 1.0 : device.ackRate;
    final ideal = 1000 / (capRate + 0.001);
    return TsigSectionCard(
      title: '时序与吞吐',
      subtitle: '基于当前 ACK 速率估算',
      trailing: TsigPill('RTT ${ideal.toStringAsFixed(1)} ms', tone: TsigTone.secondary),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigProgressRow(
            label: '预算利用',
            value: device.capabilities == null ? 0 : device.budget / device.capabilities!.rxBufferBytes,
            trailing: '${device.budget} / ${device.capabilities?.rxBufferBytes ?? 128} B',
          ),
          TsigSpace.vMd,
          TsigStackedBar(
            segments: [
              ('ACK 处理', capRate, TsigTone.primary),
              ('RTT 等待', ideal, TsigTone.secondary),
              ('重发', device.retries.toDouble(), TsigTone.warning),
            ],
            caption: '粗略分解：ACK 速率越高，RTT 等待占比越小。',
          ),
          TsigSpace.vMd,
          TsigComparisonRow(label: 'ACK 速率对比', baseline: 25, value: device.ackRate, unit: ' 行/s', tone: TsigTone.tertiary),
          TsigSpace.vMd,
          TsigSparkline(
            values: [device.ackRate, device.ackRate * 0.9, device.ackRate * 1.1, device.ackRate * 0.95, device.ackRate, device.ackRate * 1.05],
            tone: TsigTone.tertiary,
            label: '最近 ACK 速率趋势（示意）',
          ),
        ],
      ),
    );
  }
}

class _RecentLogsCard extends StatelessWidget {
  final DeviceService device;
  const _RecentLogsCard({required this.device});

  @override
  Widget build(BuildContext context) {
    final logs = device.logs.length > 40 ? device.logs.sublist(device.logs.length - 40) : device.logs;
    final lines = [
      for (final l in logs)
        TsigLogLine(
          timestamp: l.stamp,
          prefix: l.fromHost ? '» ' : '« ',
          text: l.text,
          tone: l.fromHost ? TsigTone.primary : TsigTone.neutral,
        ),
    ];
    return TsigSectionCard(
      title: '最近日志',
      subtitle: '会话内最近 40 行 TX / RX',
      child: logs.isEmpty
          ? const TsigEmptyState(compact: true, icon: Icons.terminal, title: '暂无日志', body: '连接设备并发送命令后，日志会显示在这里。')
          : TsigLogView(lines: lines, height: 240),
    );
  }
}
