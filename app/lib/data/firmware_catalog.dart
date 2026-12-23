/// Firmware compatibility catalog shared by the matrix tool and docs.
library;

class TsigFirmwareSpec {
  final String name;
  final String family;
  final String handshake;
  final String flowControl;
  final String penControl;
  final String status;
  final String settings;
  final String notes;
  const TsigFirmwareSpec(this.name, this.family, this.handshake, this.flowControl, this.penControl, this.status, this.settings, this.notes);
}

const List<TsigFirmwareSpec> kTsigFirmwareSpecs = [
  TsigFirmwareSpec('GRBL 1.1h', 'GRBL (gnea)', 'Grbl 1.1h 横幅；发送 \$\$ 读取设置', '逐行 ok + 字符计数（127 字节预算）', 'Servo: M3 S / M5；Laser: M3 S / M5；Stepper: G1 G90 Z；Servo_bachin: M3 S up/down', '? 返回 <State|MPos:...|FS:...>；实时字节 ! ~ 0x18', '\$30/\$31/\$6、\$J= 点动、\$X 解锁、\$\$/\$#/\$G', '一等公民；默认 500ms 状态轮询；支持断点续写'),
  TsigFirmwareSpec('GRBL 0.9', 'GRBL legacy', 'Grbl 0.9 横幅', '逐行 ok（无字符计数）', 'M3/M5; Z 轴步进', '? 状态报告', '\$N 设置；旧版不支持 \$J 点动', '需关闭字符计数'),
  TsigFirmwareSpec('Marlin 2.x', 'Marlin', '发送 M115，匹配 FIRMWARE_NAME:Marlin', '逐行 ok；Resend:N 重发', 'Servo: M280 P0 S；Stepper: G1 Z；EStepper: G1 E；Fan: M106/M107', '无统一状态行；M105 可选', '本地参数；M92/M203 查询', '笔控延时用毫秒 G4 P'),
  TsigFirmwareSpec('Marlin 1.1.x', 'Marlin legacy', 'M115', '逐行 ok；Resend:N', 'M280 / Z / E / Fan', '无', '本地参数', '与 2.x 命令兼容'),
  TsigFirmwareSpec('K_AT（奎享自动换纸）', 'Kvenjoy K_AT', 'M115 响应含 K_AT', '逐行 ok；Resend:N', '抬 G1G90 E0.2 F4000；落 G1G90 E6 F4000', 'paper ready / Error:', '本地参数', '支持纸张传感器；可脱机上传（TSIG-OFF 扩展）'),
  TsigFirmwareSpec('EBB / AxiDraw', 'EiBotBoard', '发送 V 或 R；解析 EBB Version', 'OK；按 XM 应答时长节流', 'SP,0/1；SC 设置', 'QS 查询', 'SC,4/5/11/12；V/VV', '步数换算 + 小数步累加；默认 100 步/mm'),
  TsigFirmwareSpec('Raw GRBL-like', '自定义板', '用户自选', '逐行等待（或定时）', '自定义模板占位符 {x} {y} {f} {power}', '可选', '无', '用于未知主板'),
  TsigFirmwareSpec('Smoothieware (预留)', 'Smoothieware', 'M115 / version', '逐行 ok', 'M3/M5 或 M280', 'get status', 'M92/M203/SD', '兼容层预留，尚未实测'),
  TsigFirmwareSpec('GrblHAL (预留)', 'GrblHAL', 'Grbl 横幅 + HAL 标识', 'GRBL 字符计数', 'M3/M5; Z; Servo', '? 状态', '\$ 设置 + HAL 扩展', '兼容 GRBL 方言'),
  TsigFirmwareSpec('ESP32 / FluidNC (预留)', 'FluidNC', 'Grbl 横幅 + FluidNC', 'GRBL 字符计数', 'M3/M5; Z', '? 状态', '\$ 设置；SD/WebUI', 'Wi-Fi 原生；TSIG-OFF 目标平台'),
];
