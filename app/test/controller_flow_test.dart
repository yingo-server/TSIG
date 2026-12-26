import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsig/base/disk/blob_store.dart';
import 'package:tsig/base/disk/kv_store.dart';
import 'package:tsig/base/net/mock_transport.dart';
import 'package:tsig/domain/domain_bridge.dart';
import 'package:tsig/domain/font/font_repository.dart';
import 'package:tsig/domain/layout/layout_engine.dart';
import 'package:tsig/domain/projects/project_repository.dart';
import 'package:tsig/domain/settings/settings_models.dart';
import 'package:tsig/domain/settings/settings_repository.dart';
import 'package:tsig/domain/settings/workspace_repository.dart';
import 'package:tsig/surface/controller/projects_controller.dart';
import 'package:tsig/surface/controller/settings_controller.dart';
import 'package:tsig/surface/controller/workspace_controller.dart';

DomainBridge _memoryDomain(MemoryKv kv, MemoryBlobStore blobs) => DomainBridge(
      fonts: FontRepository(kv: kv, blobs: blobs),
      projects: ProjectRepository(kv: kv),
      settings: SettingsRepository(kv: kv),
      workspace: WorkspaceRepository(kv: kv),
      transportFactory: (kind) => MockTransport(),
      listSerialPorts: () async => const [],
    );

void main() {
  test('controller flow: import font persists, text/layout update, remove persists', () async {
    final kv = MemoryKv();
    final blobs = MemoryBlobStore();
    final c1 = WorkspaceController(domain: _memoryDomain(kv, blobs));
    c1.autoSave = false; // 测试手动落盘
    final bytes = File('assets/fonts/tsig_demo.gfont').readAsBytesSync();
    expect(await c1.importFont('demo.gfont', bytes), isTrue);
    expect(c1.fonts.single.fileName, 'demo.gfont');
    expect(c1.selectedFont?.displayName, isNotEmpty);
    expect(c1.lastError, isNull);
    c1.setText('点石成金');
    c1.setTextSpec(const TextSpec(fontSizeMm: 20, lineSpacingMm: 6, align: TextAlignH.center));
    c1.setPage(const PageSpec(widthMm: 100, heightMm: 100, marginLeft: 5, marginRight: 5, marginTop: 5, marginBottom: 5, gridCols: 4, gridRows: 4));
    c1.setOptimizeOrder(true);
    expect(c1.layout, isNotNull);
    expect(c1.layout!.glyphCount, greaterThan(0));
    expect(c1.toolpath, isNotNull);
    await c1.persist();

    // 新控制器读取同一存储：导入字库和工作区恢复。
    final c2 = WorkspaceController(domain: _memoryDomain(kv, blobs));
    await c2.init();
    expect(c2.fonts.where((f) => f.fileName == 'demo.gfont'), isNotEmpty);
    expect(c2.selectedFont?.fileName, 'demo.gfont');
    expect(c2.text, '点石成金');
    expect(c2.textSpec.fontSizeMm, 20);
    expect(c2.textSpec.align, TextAlignH.center);
    expect(c2.page.gridCols, 4);
    expect(c2.optimizeOrder, isTrue);
    expect(await c2.removeFont(c2.fonts.indexWhere((f) => f.fileName == 'demo.gfont')), isTrue);
    expect((await FontRepository(kv: kv, blobs: blobs).loadImported()).fonts, isEmpty);
  });

  test('settings controller persists and applies through repository', () async {
    final kv = MemoryKv();
    final blobs = MemoryBlobStore();
    final domain = _memoryDomain(kv, blobs);
    final c1 = SettingsController(domain: domain);
    await c1.load();
    expect(c1.isLoaded, isTrue);
    expect(c1.settings.themeMode, TsigThemeMode.system);
    await c1.setThemeMode(TsigThemeMode.dark);
    await c1.setSeed('cinnabar');
    await c1.setContrast(1);
    await c1.setTextScale(1.25);
    await c1.setReduceMotion(true);
    await c1.setAutoSave(false);
    expect(c1.lastError, isNull);

    final c2 = SettingsController(domain: _memoryDomain(kv, blobs));
    await c2.load();
    expect(c2.settings.themeMode, TsigThemeMode.dark);
    expect(c2.settings.seedId, 'cinnabar');
    expect(c2.settings.contrastLevel, 1);
    expect(c2.settings.textScale, 1.25);
    expect(c2.settings.reduceMotion, isTrue);
    expect(c2.settings.autoSave, isFalse);
  });

  test('projects controller save / duplicate / delete persist', () async {
    final kv = MemoryKv();
    final blobs = MemoryBlobStore();
    final domain = _memoryDomain(kv, blobs);
    final ws = WorkspaceController(domain: domain)..autoSave = false;
    ws.setText('春联内容');
    ws.setPage(const PageSpec(widthMm: 700, heightMm: 140, columns: 1, gridCols: 0, gridRows: 0));
    ws.setTextSpec(const TextSpec(fontSizeMm: 30, lineSpacingMm: 6, align: TextAlignH.center));
    await ws.importFont('demo.gfont', File('assets/fonts/tsig_demo.gfont').readAsBytesSync());

    final p1 = ProjectsController(domain: domain);
    await p1.load();
    expect(p1.isLoaded, isTrue);
    await p1.saveCurrent(ws, name: '春联');
    expect(p1.lastError, isNull);
    expect(p1.items.single.name, '春联');
    expect(p1.items.single.fontName, ws.selectedFont!.displayName);

    await p1.duplicate(p1.items.single);
    expect(p1.items.length, 2);
    expect(p1.items.last.name, '春联 副本');

    final p2 = ProjectsController(domain: _memoryDomain(kv, blobs));
    await p2.load();
    expect(p2.items.length, 2);
    expect(p2.items.any((p) => p.name == '春联'), isTrue);
    await p2.delete(p2.items.first.id);
    expect(p2.items.length, 1);
  });

  test('workspace controller startJob fails gracefully without content', () async {
    final ws = WorkspaceController(domain: _memoryDomain(MemoryKv(), MemoryBlobStore()));
    // 没有字库 → 排版空，启动作业被拒绝并给出中文原因。
    expect(ws.startJob(), isFalse);
    expect(ws.lastError, isNotNull);
    expect(ws.missingChars, isEmpty);
  });
}
