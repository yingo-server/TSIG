/// TSIG Machine — MD3E machine control, telemetry, jog pad and console.
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controller/workspace_controller.dart';
import '../../../domain/machine/device_service.dart';
import '../../../domain/protocol/machine_models.dart';
import '../../../base/net/transport_factory.dart';
import '../../view/data/tsig_data.dart';
import '../../view/feedback/tsig_feedback.dart';
import '../../view/foundation/tsig_buttons.dart';
import '../../view/foundation/tsig_surface.dart';
import '../../view/inputs/tsig_inputs.dart';
import '../../view/layout/tsig_layout.dart';
import '../../view/tokens/tsig_tokens.dart';
import '../../view/tokens/tsig_tones.dart';

class MachinePage extends StatefulWidget {
  const MachinePage({super.key});

  @override
  State<MachinePage> createState() => _MachinePageState();
}

class _MachinePageState extends State<MachinePage> {
  late final TextEditingController _host;
  late final TextEditingController _port;
  late final TextEditingController _baud;
  late final TextEditingController _serial;
  late final TextEditingController _wsPath;
  late final TextEditingController _console;
  double _jogStep = 10;
  int _consoleTab = 0;
  List<String> _ports = const [];
  bool _portsLoaded = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<WorkspaceController>().profile;
    _host = TextEditingController(text: p.host);
    _port = TextEditingController(text: '${p.port}');
    _baud = TextEditingController(text: '${p.baud}');
    _serial = TextEditingController(text: p.serialPort);
    _wsPath = TextEditingController(text: p.wsPath);
    _console = TextEditingController();
  }

  @override
  void dispose() {
    _host.dispose();
    _port.dispose();
    _baud.dispose();
    _serial.dispose();
    _wsPath.dispose();
    _console.dispose();
    super.dispose();
  }

  Future<void> _refreshPorts() async {
    final ports = await listSerialPorts();
    if (!mounted) return;
    setState(() {
      _ports = ports;
      _portsLoaded = true;
      if (_serial.text.isEmpty && ports.isNotEmpty) _serial.text = ports.first;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final device = state.device;
    final window = TsigBreakpoints.of(MediaQuery.sizeOf(context).width);
    final wide = window == TsigWindowSize.expanded || window == TsigWindowSize.large || window == TsigWindowSize.extraLarge;
    return ListenableBuilder(
      listenable: device,
      builder: (context, _) {
        return SingleChildScrollView(
          padding: TsigInsets.page(window),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: TsigSizes.contentMax),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(context, state, device),
                  TsigSpace.vLg,
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: Column(children: [
                          _connectionCard(context, state, device),
                          TsigSpace.vLg,
                          _telemetryCard(context, device),
                        ])),
                        TsigSpace.hLg,
                        Expanded(flex: 6, child: Column(children: [
                          _controlCard(context, state, device),
                          TsigSpace.vLg,
                          _consoleCard(context, device),
                        ])),
                      ],
                    )
                  else ...[
                    _connectionCard(context, state, device),
                    TsigSpace.vLg,
                    _telemetryCard(context, device),
                    TsigSpace.vLg,
                    _controlCard(context, state, device),
                    TsigSpace.vLg,
                    _consoleCard(context, device),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context, WorkspaceController state, DeviceService device) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final stateValue = switch (device.phase) {
      DevicePhase.ready => TsigState.success,
      DevicePhase.running => TsigState.running,
      DevicePhase.paused => TsigState.warning,
      DevicePhase.error => TsigState.error,
      _ => TsigState.offline,
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: TsigShapes.rLg),
          alignment: Alignment.center,
          child: Icon(Icons.print_outlined, size: TsigSizes.iconLg, color: scheme.onSecondaryContainer),
        ),
        TsigSpace.hMd,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('机器控制', style: theme.textTheme.headlineSmallEmphasized),
              TsigSpace.vXxs,
              Text(
                '${state.profile.name} · ${state.profile.firmware.title} · ${state.profile.endpoint}',
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        TsigStatePill(stateValue, label: device.phaseLabel),
      ],
    );
  }

  Widget _connectionCard(BuildContext context, WorkspaceController state, DeviceService device) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = state.profile;
    final busy = device.phase == DevicePhase.connecting || device.phase == DevicePhase.handshaking;
    void update(MachineProfile next) => context.read<WorkspaceController>().setProfile(next);
    return TsigSectionCard(
      title: '连接',
      subtitle: '${p.firmware.title} · ${p.transport.title}',
      trailing: TsigPill(device.phaseLabel, tone: device.isReady ? TsigTone.tertiary : TsigTone.neutral),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TsigDropdownField<FirmwareFamily>(
                  label: '固件方言',
                  value: p.firmware,
                  items: FirmwareFamily.values,
                  labelOf: (f) => f.title,
                  icon: Icons.memory,
                  onChanged: (f) => update(p.copyWith(firmware: f)),
                ),
              ),
              TsigSpace.hSm,
              Expanded(
                child: TsigDropdownField<TransportKind>(
                  label: '传输',
                  value: p.transport,
                  items: TransportKind.values,
                  labelOf: (t) => t.title,
                  icon: Icons.cable_outlined,
                  onChanged: (t) => update(p.copyWith(transport: t)),
                ),
              ),
            ],
          ),
          TsigSpace.vMd,
          if (p.transport == TransportKind.tcp || p.transport == TransportKind.websocket) ...[
            Row(
              children: [
                Expanded(flex: 3, child: TsigTextField(label: '主机 / IP', controller: _host, prefixIcon: Icons.dns_outlined, onChanged: (v) => update(p.copyWith(host: v)))),
                TsigSpace.hSm,
                Expanded(flex: 2, child: TsigTextField(label: '端口', controller: _port, keyboardType: TextInputType.number, prefixIcon: Icons.numbers, onChanged: (v) => update(p.copyWith(port: int.tryParse(v) ?? p.port)))),
              ],
            ),
            if (p.transport == TransportKind.websocket) ...[
              TsigSpace.vSm,
              TsigTextField(label: 'WebSocket 路径', controller: _wsPath, prefixIcon: Icons.route_outlined, onChanged: (v) => update(p.copyWith(wsPath: v))),
            ],
          ] else if (p.transport == TransportKind.serial) ...[
            Row(
              children: [
                Expanded(child: TsigTextField(label: '串口', controller: _serial, hint: '/dev/ttyUSB0 或 COM3', prefixIcon: Icons.usb, onChanged: (v) => update(p.copyWith(serialPort: v)))),
                TsigSpace.hSm,
                Expanded(child: TsigTextField(label: '波特率', controller: _baud, keyboardType: TextInputType.number, prefixIcon: Icons.speed, onChanged: (v) => update(p.copyWith(baud: int.tryParse(v) ?? p.baud)))),
              ],
            ),
            TsigSpace.vSm,
            Row(
              children: [
                TsigOutlinedButton(label: '刷新串口', icon: Icons.refresh, size: TsigButtonSize.small, onPressed: _refreshPorts),
                TsigSpace.hSm,
                Expanded(
                  child: _ports.isEmpty
                      ? Text(_portsLoaded ? '未发现串口' : '点击刷新以列出可用串口', style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant))
                      : TsigDropdownField<String>(
                          label: '可用串口',
                          value: _ports.contains(_serial.text) ? _serial.text : _ports.first,
                          items: _ports,
                          labelOf: (s) => s,
                          onChanged: (s) {
                            _serial.text = s;
                            update(p.copyWith(serialPort: s));
                          },
                        ),
                ),
              ],
            ),
          ] else
            TsigBanner(
              tone: TsigTone.info,
              title: 'Mock 模拟器',
              message: '无需硬件即可验证握手、状态轮询、字符计数流式发送与错误恢复。控制台输入 ERROR / INJECT_ALARM 可注入错误。',
            ),
          TsigSpace.vLg,
          TsigButtonBar(children: [
            if (device.isConnected)
              TsigOutlinedButton(label: '断开连接', icon: Icons.link_off, onPressed: device.disconnect)
            else
              TsigFilledButton(
                label: busy ? '连接中…' : '连接',
                icon: Icons.link,
                loading: busy,
                expanded: true,
                onPressed: busy
                    ? null
                    : () {
                        context.read<WorkspaceController>().persist();
                        device.connect(p);
                      },
              ),
            TsigTextButton(
              label: '恢复默认',
              onPressed: () {
                context.read<WorkspaceController>().setProfile(const MachineProfile());
                _host.text = '192.168.4.1';
                _port.text = '8080';
                _baud.text = '115200';
                _serial.text = '';
                _wsPath.text = '/ws';
                showTsigSnack(context, '机器配置已恢复默认');
              },
            ),
          ]),
          if (device.lastError != null) ...[
            TsigSpace.vMd,
            TsigBanner(message: device.lastError!, title: '连接 / 设备错误', tone: TsigTone.danger),
          ],
        ],
      ),
    );
  }

  Widget _telemetryCard(BuildContext context, DeviceService device) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return TsigSectionCard(
      title: '状态与遥测',
      subtitle: device.statusLine,
      trailing: TsigPill(device.machineState, tone: TsigTone.neutral),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigMetricGrid(
            minItemWidth: 140,
            aspectRatio: 1.9,
            children: [
              TsigStatCard(label: 'X 位置', value: device.posX.toStringAsFixed(2), unit: 'mm', icon: Icons.east, tone: TsigTone.primary),
              TsigStatCard(label: 'Y 位置', value: device.posY.toStringAsFixed(2), unit: 'mm', icon: Icons.north, tone: TsigTone.secondary),
              TsigStatCard(label: 'Z 位置', value: device.posZ.toStringAsFixed(2), unit: 'mm', icon: Icons.height, tone: TsigTone.tertiary),
              TsigStatCard(label: 'ACK 速率', value: device.ackRate.toStringAsFixed(1), unit: '行/秒', icon: Icons.speed, tone: TsigTone.primary),
              TsigStatCard(label: '字符预算', value: '${device.budget}', unit: 'B', icon: Icons.memory, tone: TsigTone.secondary),
              TsigStatCard(label: '重发次数', value: '${device.retries}', icon: Icons.replay, tone: device.retries == 0 ? TsigTone.neutral : TsigTone.warning),
            ],
          ),
          TsigSpace.vMd,
          TsigProgressRow(
            label: device.jobTotal == 0 ? '尚无作业' : '作业进度',
            value: device.jobTotal == 0 ? null : device.jobProgress,
            trailing: '${device.jobAcked} / ${device.jobTotal}',
            indeterminate: device.jobTotal == 0,
          ),
          TsigSpace.vSm,
          Wrap(
            spacing: TsigSpace.sm,
            runSpacing: TsigSpace.sm,
            children: [
              TsigPill('阶段 ${device.phaseLabel}', tone: TsigTone.primary),
              if (device.lastJobDuration != null) TsigPill('上次 ${(device.lastJobDuration!.inMilliseconds / 1000).toStringAsFixed(1)} s', tone: TsigTone.tertiary),
              TsigPill('流控 ${device.dialect.capabilities.characterCounting ? '字符计数' : '逐行 ACK'}', tone: TsigTone.secondary),
              TsigPill('缓冲 ${device.dialect.capabilities.rxBufferBytes} B', tone: TsigTone.neutral),
            ],
          ),
        ],
      ),
    );
  }

  Widget _controlCard(BuildContext context, WorkspaceController state, DeviceService device) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ready = device.isReady;
    final running = device.phase == DevicePhase.running;
    final paused = device.phase == DevicePhase.paused;
    return TsigSectionCard(
      title: '手动控制',
      subtitle: '点动 · 回原点 · 抬落笔 · 作业控制',
      trailing: TsigPill(ready ? '已就绪' : '未就绪', tone: ready ? TsigTone.tertiary : TsigTone.neutral),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TsigSegmentedField<double>(
                  options: const [(0.1, '0.1', null), (1.0, '1', null), (5.0, '5', null), (10.0, '10', null), (50.0, '50', null)],
                  selected: const [0.1, 1.0, 5.0, 10.0, 50.0].contains(_jogStep) ? _jogStep : 10,
                  onChanged: (v) => setState(() => _jogStep = v),
                  expanded: true,
                ),
              ),
            ],
          ),
          TsigSpace.vXs,
          Text('点动步长（mm）', style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
          TsigSpace.vLg,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _JogPad(step: _jogStep, enabled: ready, onJog: (dx, dy) => device.jog(dx, dy), onHome: device.home),
              TsigSpace.hLg,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: TsigSpace.sm,
                      runSpacing: TsigSpace.sm,
                      children: [
                        TsigOutlinedButton(label: '回原点', icon: Icons.home_outlined, size: TsigButtonSize.small, onPressed: ready ? device.home : null),
                        TsigOutlinedButton(label: '设当前为原点', icon: Icons.my_location, size: TsigButtonSize.small, onPressed: ready ? device.setOrigin : null),
                        TsigOutlinedButton(label: '同步笔控设置', icon: Icons.tune, size: TsigButtonSize.small, onPressed: ready ? device.applySettings : null),
                        TsigOutlinedButton(label: '查询状态', icon: Icons.help_outline, size: TsigButtonSize.small, onPressed: ready ? () => device.sendRaw('?') : null),
                        TsigFilledButton(label: '落笔测试', icon: Icons.draw_outlined, size: TsigButtonSize.small, tonal: true, onPressed: ready ? () => device.penTest(true) : null),
                        TsigFilledButton(label: '抬笔测试', icon: Icons.draw_outlined, size: TsigButtonSize.small, tonal: true, onPressed: ready ? () => device.penTest(false) : null),
                      ],
                    ),
                    TsigSpace.vMd,
                    TsigBanner(
                      tone: TsigTone.info,
                      message: 'GRBL 暂停发送实时字节 !，继续发送 ~；停止只停止入队，不发送软复位。点动使用 \$J=G91。',
                    ),
                  ],
                ),
              ),
            ],
          ),
          TsigSpace.vLg,
          Row(
            children: [
              Expanded(
                child: TsigFilledButton(
                  label: '暂停',
                  icon: Icons.pause,
                  tonal: true,
                  onPressed: running ? device.pauseJob : null,
                ),
              ),
              TsigSpace.hSm,
              Expanded(
                child: TsigFilledButton(
                  label: '继续',
                  icon: Icons.play_arrow,
                  tonal: true,
                  onPressed: paused ? device.resumeJob : null,
                ),
              ),
              TsigSpace.hSm,
              Expanded(
                child: TsigOutlinedButton(
                  label: '停止',
                  icon: Icons.stop,
                  onPressed: (running || paused) ? device.stopJob : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _consoleCard(BuildContext context, DeviceService device) {
    final logs = device.logs;
    final shown = logs.length > 220 ? logs.sublist(logs.length - 220) : logs;
    final lines = [
      for (final l in shown)
        TsigLogLine(
          timestamp: l.stamp,
          prefix: l.fromHost ? '» ' : '« ',
          text: l.text,
          tone: l.fromHost ? TsigTone.primary : TsigTone.neutral,
        ),
    ];
    return TsigSectionCard(
      title: '命令控制台',
      subtitle: 'TX / RX 原始日志（最多保留 ${DeviceService.maxLogs} 行）',
      trailing: TsigTextButton(label: '清空', icon: Icons.delete_outline, onPressed: device.clearLogs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigLogView(lines: lines, height: TsigSizes.consoleHeight),
          TsigSpace.vMd,
          Row(
            children: [
              Expanded(
                child: TsigTextField(
                  label: '发送原始命令',
                  hint: 'G0 X10 Y10 F3000',
                  controller: _console,
                  prefixIcon: Icons.terminal,
                  onSubmitted: (v) {
                    if (v.trim().isEmpty) return;
                    device.sendRaw(v);
                    _console.clear();
                  },
                ),
              ),
              TsigSpace.hSm,
              TsigFilledButton(
                label: '发送',
                icon: Icons.send_outlined,
                onPressed: () {
                  final v = _console.text;
                  if (v.trim().isEmpty) return;
                  device.sendRaw(v);
                  _console.clear();
                },
              ),
            ],
          ),
          TsigSpace.vMd,
          Wrap(
            spacing: TsigSpace.sm,
            runSpacing: TsigSpace.sm,
            children: [
              for (final cmd in const ['?', '\$\$', 'M115', 'V', 'QS', 'ERROR', 'INJECT_ALARM'])
                ActionChip(
                  label: Text(cmd, style: const TextStyle(fontFamily: 'monospace')),
                  onPressed: () => device.sendRaw(cmd),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _JogPad extends StatelessWidget {
  final double step;
  final bool enabled;
  final void Function(double dx, double dy) onJog;
  final VoidCallback onHome;

  const _JogPad({required this.step, required this.enabled, required this.onJog, required this.onHome});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget pad(IconData icon, double dx, double dy, {String? tip}) {
      return IconButton.filledTonal(
        tooltip: tip ?? 'X ${dx >= 0 ? '+' : ''}${dx.toStringAsFixed(1)} / Y ${dy >= 0 ? '+' : ''}${dy.toStringAsFixed(1)}',
        onPressed: enabled ? () => onJog(dx, dy) : null,
        icon: Icon(icon),
      );
    }

    return Container(
      padding: const EdgeInsets.all(TsigSpace.sm),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: TsigShapes.rLg,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          pad(Icons.keyboard_arrow_up, 0, -step),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              pad(Icons.keyboard_arrow_left, -step, 0),
              const SizedBox(width: TsigSpace.sm),
              IconButton.filled(
                tooltip: '回原点',
                onPressed: enabled ? onHome : null,
                icon: const Icon(Icons.home_outlined),
              ),
              const SizedBox(width: TsigSpace.sm),
              pad(Icons.keyboard_arrow_right, step, 0),
            ],
          ),
          pad(Icons.keyboard_arrow_down, 0, step),
        ],
      ),
    );
  }
}
