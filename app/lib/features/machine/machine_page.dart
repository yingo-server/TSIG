import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../core/app_state.dart';
import '../../core/device/device_service.dart';
import '../../core/protocol/machine_models.dart';
import '../../core/transport/transport_factory.dart';
import '../../widgets/tsig_widgets.dart';

class MachinePage extends StatefulWidget {
  const MachinePage({super.key});

  @override
  State<MachinePage> createState() => _MachinePageState();
}

class _MachinePageState extends State<MachinePage> {
  late TextEditingController _host;
  late TextEditingController _port;
  late TextEditingController _baud;
  late TextEditingController _serial;
  final TextEditingController _console = TextEditingController();
  double _jogStep = 10;
  List<String> _ports = const [];
  bool _portsLoaded = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<AppState>().profile;
    _host = TextEditingController(text: p.host);
    _port = TextEditingController(text: '${p.port}');
    _baud = TextEditingController(text: '${p.baud}');
    _serial = TextEditingController(text: p.serialPort);
  }

  @override
  void dispose() {
    _host.dispose();
    _port.dispose();
    _baud.dispose();
    _serial.dispose();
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
    final state = context.watch<AppState>();
    final device = state.device;
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: device,
      builder: (context, _) {
        return LayoutBuilder(builder: (context, c) {
          final wide = c.maxWidth >= 1000;
          final left = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _connectionCard(context, state, device),
              const SizedBox(height: 12),
              _statusCard(context, state, device),
              const SizedBox(height: 12),
              _controlCard(context, state, device),
            ],
          );
          final console = _consoleCard(context, device, theme);
          if (wide) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(theme, device),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 440, child: left),
                      const SizedBox(width: 14),
                      Expanded(child: console),
                    ],
                  ),
                ],
              ),
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(theme, device),
                const SizedBox(height: 10),
                left,
                const SizedBox(height: 12),
                console,
              ],
            ),
          );
        });
      },
    );
  }

  Widget _header(ThemeData theme, DeviceService device) {
    final color = switch (device.phase) {
      DevicePhase.ready => TsigColors.jade,
      DevicePhase.running => TsigColors.gold,
      DevicePhase.paused => TsigColors.goldDeep,
      DevicePhase.error => TsigColors.cinnabar,
      _ => theme.colorScheme.onSurface.withValues(alpha: 0.6),
    };
    return Row(
      children: [
        const TsigIcon(TsigIcons.machine, size: 20, color: TsigColors.gold),
        const SizedBox(width: 8),
        Text('机器控制', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(width: 12),
        StatusPill('${device.phaseLabel} · ${device.profile.firmware.title}', color: color),
        const Spacer(),
        Flexible(
          child: Text(
            device.profile.endpoint,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  Widget _connectionCard(BuildContext context, AppState state, DeviceService device) {
    final p = state.profile;
    final busy = device.phase == DevicePhase.connecting || device.phase == DevicePhase.handshaking;
    final connected = device.isConnected;
    void update(MachineProfile np) => context.read<AppState>().setProfile(np);

    return SectionCard(
      title: '连接',
      subtitle: '${p.firmware.title} · ${p.transport.title}',
      icon: TsigIcons.link,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TsigDropdown<FirmwareFamily>(
                  label: '固件方言',
                  value: p.firmware,
                  items: FirmwareFamily.values,
                  labelOf: (f) => f.title,
                  onChanged: (f) => update(p.copyWith(firmware: f)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TsigDropdown<TransportKind>(
                  label: '传输',
                  value: p.transport,
                  items: TransportKind.values,
                  labelOf: (t) => t.title,
                  onChanged: (t) => update(p.copyWith(transport: t)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (p.transport == TransportKind.tcp || p.transport == TransportKind.websocket) ...[
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _host,
                    decoration: tsigInput('主机 / IP', hint: '192.168.4.1'),
                    onChanged: (v) => update(p.copyWith(host: v)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _port,
                    keyboardType: TextInputType.number,
                    decoration: tsigInput('端口'),
                    onChanged: (v) => update(p.copyWith(port: int.tryParse(v) ?? p.port)),
                  ),
                ),
              ],
            ),
            if (p.transport == TransportKind.websocket) ...[
              const SizedBox(height: 8),
              TextFormField(
                initialValue: p.wsPath,
                decoration: tsigInput('WebSocket 路径'),
                onChanged: (v) => update(p.copyWith(wsPath: v)),
              ),
            ],
          ] else if (p.transport == TransportKind.serial) ...[
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _serial,
                    decoration: tsigInput('串口', hint: '/dev/ttyUSB0 或 COM3'),
                    onChanged: (v) => update(p.copyWith(serialPort: v)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _baud,
                    keyboardType: TextInputType.number,
                    decoration: tsigInput('波特率'),
                    onChanged: (v) => update(p.copyWith(baud: int.tryParse(v) ?? p.baud)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _refreshPorts,
                  icon: const TsigIcon(TsigIcons.sync, size: 14),
                  label: const Text('刷新串口'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ports.isEmpty
                      ? Text(_portsLoaded ? '未发现串口' : '点击刷新以列出可用串口', style: Theme.of(context).textTheme.bodySmall)
                      : TsigDropdown<String>(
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
          ] else ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: TsigColors.jade.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Mock 模拟器：无需硬件即可验证握手、状态轮询、流式发送与错误处理。输入 ERROR / INJECT_ALARM 可注入错误。',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: connected
                    ? OutlinedButton.icon(
                        onPressed: () => device.disconnect(),
                        icon: const Icon(Icons.link_off, size: 16),
                        label: const Text('断开'),
                      )
                    : FilledButton.icon(
                        onPressed: busy ? null : () {
                          context.read<AppState>().persist();
                          device.connect(p);
                        },
                        icon: const TsigIcon(TsigIcons.plug, size: 15),
                        label: Text(busy ? '连接中…' : '连接'),
                      ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () async {
                  final state = context.read<AppState>();
                  state.setProfile(const MachineProfile());
                  _host.text = '192.168.4.1';
                  _port.text = '8080';
                  _baud.text = '115200';
                  _serial.text = '';
                },
                child: const Text('恢复默认'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusCard(BuildContext context, AppState state, DeviceService device) {
    final theme = Theme.of(context);
    final progress = device.jobTotal == 0 ? 0.0 : device.jobProgress;
    return SectionCard(
      title: '状态与遥测',
      subtitle: device.statusLine,
      icon: TsigIcons.mdiTimer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusPill('状态 ${device.machineState}', color: TsigColors.gold),
              StatusPill('X ${device.posX.toStringAsFixed(2)}', color: TsigColors.jade),
              StatusPill('Y ${device.posY.toStringAsFixed(2)}', color: TsigColors.jade),
              StatusPill('ACK ${device.ackRate.toStringAsFixed(1)} 行/秒', color: const Color(0xFF7FA6C9)),
              StatusPill('预算 ${device.budget}', color: TsigColors.goldDeep),
              if (device.retries > 0) StatusPill('重发 ${device.retries}', color: TsigColors.cinnabar),
              if (device.lastJobDuration != null)
                StatusPill('用时 ${(device.lastJobDuration!.inMilliseconds / 1000).toStringAsFixed(1)} s', color: TsigColors.jade),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    color: TsigColors.gold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text('${device.jobAcked}/${device.jobTotal}', style: theme.textTheme.bodySmall),
            ],
          ),
          if (device.lastError != null) ...[
            const SizedBox(height: 8),
            Text(device.lastError!, style: theme.textTheme.bodySmall?.copyWith(color: TsigColors.cinnabar)),
          ],
        ],
      ),
    );
  }

  Widget _controlCard(BuildContext context, AppState state, DeviceService device) {
    final ready = device.isReady;
    final stepOptions = const [0.1, 1.0, 5.0, 10.0, 50.0];
    final running = device.phase == DevicePhase.running;
    final paused = device.phase == DevicePhase.paused;
    return SectionCard(
      title: '手动控制',
      subtitle: '点动、回原点、抬落笔与作业控制',
      icon: TsigIcons.pen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TsigDropdown<double>(
                  label: '点动步长 mm',
                  value: stepOptions.contains(_jogStep) ? _jogStep : 10,
                  items: stepOptions,
                  labelOf: (v) => '$v mm',
                  onChanged: (v) => setState(() => _jogStep = v),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: ready ? () => device.penTest(true) : null,
                  icon: const TsigIcon(TsigIcons.pen, size: 14),
                  label: const Text('落笔测试'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: ready ? () => device.penTest(false) : null,
                  icon: const TsigIcon(TsigIcons.pen, size: 14),
                  label: const Text('抬笔测试'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SizedBox(
                width: 190,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _jogButton(device, Icons.keyboard_arrow_up, 0, -_jogStep, ready),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _jogButton(device, Icons.keyboard_arrow_left, -_jogStep, 0, ready),
                        const SizedBox(width: 8),
                        _jogButton(device, Icons.home_outlined, 0, 0, ready, onTap: () => device.home()),
                        const SizedBox(width: 8),
                        _jogButton(device, Icons.keyboard_arrow_right, _jogStep, 0, ready),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _jogButton(device, Icons.keyboard_arrow_down, 0, _jogStep, ready),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(onPressed: ready ? () => device.home() : null, child: const Text('回原点 (0,0)')),
                    OutlinedButton(onPressed: ready ? () => device.setOrigin() : null, child: const Text('设当前为原点 G92')),
                    OutlinedButton(onPressed: ready ? () => device.applySettings() : null, child: const Text('同步笔控设置')),
                    OutlinedButton(onPressed: ready ? () => device.sendRaw('?') : null, child: const Text('查询状态 ?')),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: running ? device.pauseJob : null,
                  icon: const TsigIcon(TsigIcons.pause, size: 14),
                  label: const Text('暂停'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: paused ? device.resumeJob : null,
                  icon: const TsigIcon(TsigIcons.play, size: 14),
                  label: const Text('继续'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: (running || paused) ? device.stopJob : null,
                  icon: const TsigIcon(TsigIcons.stop, size: 14),
                  label: const Text('停止'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '提示：GRBL 的暂停发送实时字节 !，继续发送 ~；停止只停止入队，不发送软复位。',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _jogButton(DeviceService device, IconData icon, double dx, double dy, bool ready, {VoidCallback? onTap}) {
    return IconButton.filledTonal(
      onPressed: ready ? (onTap ?? () => device.jog(dx, dy)) : null,
      icon: Icon(icon),
      tooltip: onTap != null ? '回原点' : 'X ${dx >= 0 ? '+' : ''}${dx.toStringAsFixed(1)}  Y ${dy >= 0 ? '+' : ''}${dy.toStringAsFixed(1)}',
    );
  }

  Widget _consoleCard(BuildContext context, DeviceService device, ThemeData theme) {
    final logs = device.logs;
    final shown = logs.length > 180 ? logs.sublist(logs.length - 180) : logs;
    return SectionCard(
      title: '命令控制台',
      subtitle: 'TX / RX 原始日志（最多保留 ${DeviceService.maxLogs} 行）',
      icon: TsigIcons.terminal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 380,
            decoration: BoxDecoration(
              color: const Color(0xFF0F0D0A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: TsigColors.gold.withValues(alpha: 0.25)),
            ),
            child: shown.isEmpty
                ? const Center(child: Text('暂无日志', style: TextStyle(color: TsigColors.goldLight)))
                : ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: shown.length,
                    itemBuilder: (context, i) {
                      final l = shown[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 1.5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.stamp, style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Colors.white38)),
                            const SizedBox(width: 8),
                            Text(l.fromHost ? '»' : '«',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: l.fromHost ? TsigColors.goldLight : TsigColors.paper.withValues(alpha: 0.75),
                                )),
                            const SizedBox(width: 6),
                            Expanded(
                              child: SelectableText(
                                l.text,
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                  color: l.fromHost ? TsigColors.goldLight : TsigColors.paper.withValues(alpha: 0.9),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _console,
                  style: const TextStyle(fontFamily: 'monospace'),
                  decoration: tsigInput('发送原始命令', hint: 'G0 X10 Y10 F3000'),
                  onSubmitted: (v) {
                    if (v.trim().isEmpty) return;
                    device.sendRaw(v);
                    _console.clear();
                  },
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () {
                  final v = _console.text;
                  if (v.trim().isEmpty) return;
                  device.sendRaw(v);
                  _console.clear();
                },
                icon: const TsigIcon(TsigIcons.share, size: 15),
                label: const Text('发送'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final cmd in const ['?', '\$\$', 'M115', 'V', 'QS', 'ERROR', 'INJECT_ALARM'])
                ActionChip(
                  label: Text(cmd, style: const TextStyle(fontFamily: 'monospace')),
                  onPressed: () => device.sendRaw(cmd),
                ),
              ActionChip(
                label: const Text('清空日志'),
                onPressed: device.clearLogs,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
