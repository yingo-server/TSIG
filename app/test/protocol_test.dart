import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsig/domain/font/gfont_codec.dart';
import 'package:tsig/domain/layout/layout_engine.dart';
import 'package:tsig/domain/layout/path_planner.dart';
import 'package:tsig/domain/protocol/dialects.dart';
import 'package:tsig/domain/protocol/job_streamer.dart';
import 'package:tsig/domain/protocol/machine_models.dart';

void main() {
  late final font = GFontCodec.parse(
    Uint8List.fromList(File('assets/fonts/tsig_demo.gfont').readAsBytesSync()),
  );

  LayoutResult doLayout(String text) => LayoutEngine.layout(
        text: text,
        fonts: [font],
        page: const PageSpec(widthMm: 100, heightMm: 100, marginLeft: 5, marginRight: 5, marginTop: 5, marginBottom: 5),
        spec: const TextSpec(fontSizeMm: 10),
      );

  Toolpath doPath(String text, MachineProfile p) =>
      PathPlanner.fromLayout(layout: doLayout(text), profile: p);

  test('GRBL compile contains start, pen and motion commands', () {
    final profile = const MachineProfile(drawFeed: 1500, jogFeed: 3000, autoZero: true);
    final lines = GrblDialect().compileToolpath(doPath('点石', profile), profile).map((e) => e.text).toList();
    expect(lines.first, 'G21');
    expect(lines, contains('G90'));
    expect(lines, contains('G92 X0 Y0'));
    expect(lines.any((l) => l.startsWith('M3 S')), isTrue);
    expect(lines, contains('M5'));
    expect(lines.any((l) => l.startsWith('G1 X')), isTrue);
    expect(lines.any((l) => l.startsWith('G0 X')), isTrue);
  });

  test('Marlin and KAT pen commands differ', () {
    const profile = MachineProfile(firmware: FirmwareFamily.marlin, pen: PenConfig(kind: PenKind.servo));
    final marlin = MarlinDialect().compileToolpath(doPath('石', profile), profile).map((e) => e.text).toList();
    expect(marlin.any((l) => l.startsWith('M280 P0 S')), isTrue);
    final kat = KatDialect().compileToolpath(doPath('石', profile), profile).map((e) => e.text).toList();
    expect(kat, contains('G1G90 E0.2 F4000'));
    expect(kat, contains('G1G90 E6 F4000'));
  });

  test('EBB compile uses XM/SP and relative steps', () {
    const profile = MachineProfile(firmware: FirmwareFamily.ebb, drawFeed: 1500, jogFeed: 3000);
    final ebb = EbbDialect().compileToolpath(doPath('点', profile), profile).map((e) => e.text).toList();
    expect(ebb.first.startsWith('SP,1,'), isTrue);
    expect(ebb.any((l) => l.startsWith('XM,')), isTrue);
    expect(ebb.any((l) => l.startsWith('SP,0,')), isTrue);
  });

  test('GRBL line parser', () {
    final d = GrblDialect();
    expect(d.parseLine('ok').kind, DeviceEventKind.ack);
    final err = d.parseLine('error:20');
    expect(err.kind, DeviceEventKind.error);
    expect(err.code, 20);
    final st = d.parseLine('<Idle|MPos:1.500,2.250,0.000|FS:0,0>');
    expect(st.kind, DeviceEventKind.status);
    expect(st.state, 'Idle');
    expect(st.x, 1.5);
    expect(st.y, 2.25);
    expect(d.parseLine('ALARM:1').kind, DeviceEventKind.alarm);
    expect(d.parseLine('Resend: 12').line, 12);
    expect(d.parseLine('paper ready').kind, DeviceEventKind.sensor);
  });

  test('character counting budget <= 127 bytes', () {
    final lines = [for (var i = 0; i < 10; i++) CommandLine(i, 'G1 X${i.toString().padLeft(3, '0')} Y123.456 F1500')];
    final sent = <String>[];
    final streamer = JobStreamer(
      lines: lines,
      mode: StreamMode.characterCounting,
      send: (text, line) => sent.add(text),
    );
    streamer.start();
    expect(sent.length, lessThan(lines.length));
    final budgetUsed = sent.fold<int>(0, (s, l) => s + l.length + 1);
    expect(budgetUsed, lessThanOrEqualTo(127));
    streamer.onDeviceAck();
    expect(sent.length, greaterThan(1));
    streamer.abort();
  });

  test('line ack mode sends one line at a time and completes', () {
    final lines = [for (var i = 0; i < 3; i++) CommandLine(i, 'G1 X$i Y$i')];
    final sent = <String>[];
    var done = false;
    final streamer = JobStreamer(
      lines: lines,
      mode: StreamMode.lineAck,
      send: (text, line) => sent.add(text),
      onDone: () => done = true,
    );
    streamer.start();
    expect(sent.length, 1);
    streamer.onDeviceAck();
    expect(sent.length, 2);
    streamer.onDeviceAck();
    streamer.onDeviceAck();
    expect(done, isTrue);
  });

  test('layout missing chars and pages', () {
    final r = LayoutEngine.layout(
      text: '点石成金X',
      fonts: [font],
      page: const PageSpec(widthMm: 60, heightMm: 60, marginLeft: 2, marginRight: 2, marginTop: 2, marginBottom: 2),
      spec: const TextSpec(fontSizeMm: 10),
    );
    expect(r.missing, [0x58]);
    expect(r.glyphCount, 4);
    final r2 = LayoutEngine.layout(
      text: List.filled(80, '点').join(),
      fonts: [font],
      page: const PageSpec(widthMm: 60, heightMm: 60, marginLeft: 2, marginRight: 2, marginTop: 2, marginBottom: 2),
      spec: const TextSpec(fontSizeMm: 10, lineSpacingMm: 2),
    );
    expect(r2.pages.length, greaterThan(1));
  });

  test('path planner transforms and simplification', () {
    const profile = MachineProfile(invertX: true, offsetX: 5);
    final path = doPath('石', profile);
    expect(path.strokes, isNotEmpty);
    expect(path.drawLengthMm, greaterThan(0));
    expect(path.estimateSeconds(profile), greaterThan(0));
    final pts = [const PathPoint(0, 0), const PathPoint(1, 0.01), const PathPoint(2, 0), const PathPoint(3, 3)];
    final simp = PathPlanner.simplify(pts, 0.1);
    expect(simp.length, lessThan(pts.length));
  });
}
