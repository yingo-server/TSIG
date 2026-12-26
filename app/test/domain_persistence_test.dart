import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsig/base/disk/blob_store.dart';
import 'package:tsig/base/disk/kv_store.dart';
import 'package:tsig/domain/font/font_repository.dart';
import 'package:tsig/domain/layout/layout_engine.dart';
import 'package:tsig/domain/projects/project_models.dart';
import 'package:tsig/domain/projects/project_repository.dart';
import 'package:tsig/domain/protocol/machine_models.dart';
import 'package:tsig/domain/settings/settings_models.dart';
import 'package:tsig/domain/settings/settings_repository.dart';
import 'package:tsig/domain/settings/workspace_repository.dart';
import 'package:tsig/kernel/kernel.dart';
import 'package:tsig/kernel/module.dart';

void main() {
  group('repositories persist and recover', () {
    test('FontRepository saves blob + index, loads, removes', () async {
      final kv = MemoryKv();
      final blobs = MemoryBlobStore();
      final repo = FontRepository(kv: kv, blobs: blobs);
      final demo = File('assets/fonts/tsig_demo.gfont').readAsBytesSync();
      final saved = await repo.saveImported('demo.gfont', demo);
      expect(saved.displayName, isNotEmpty);
      expect(saved.blobName, isNotNull);
      expect(await blobs.list(), [saved.blobName]);

      final loaded = await repo.loadImported();
      expect(loaded.warnings, isEmpty);
      expect(loaded.fonts.length, 1);
      expect(loaded.fonts.single.displayName, saved.displayName);
      expect(loaded.fonts.single.font.glyphs.length, saved.font.glyphs.length);

      // 同名再次保存会替换索引并删除旧 blob。
      final saved2 = await repo.saveImported('demo.gfont', demo);
      expect(await blobs.list(), [saved2.blobName]);
      final again = await repo.loadImported();
      expect(again.fonts.length, 1);

      await repo.remove('demo.gfont');
      expect((await repo.loadImported()).fonts, isEmpty);
      expect(await blobs.list(), isEmpty);
    });

    test('FontRepository tolerates missing blob and bad index', () async {
      final kv = MemoryKv();
      final blobs = MemoryBlobStore();
      final demo = File('assets/fonts/tsig_demo.gfont').readAsBytesSync();
      final repo = FontRepository(kv: kv, blobs: blobs);
      final saved = await repo.saveImported('demo.gfont', demo);
      await blobs.delete(saved.blobName!);
      final r = await repo.loadImported();
      expect(r.fonts, isEmpty);
      expect(r.warnings.single, contains('字库文件缺失'));

      await kv.write(FontRepository.indexKey, 'not-json');
      final r2 = await repo.loadImported();
      expect(r2.fonts, isEmpty);
    });

    test('FontRepository rejects invalid bytes', () async {
      final repo = FontRepository(kv: MemoryKv(), blobs: MemoryBlobStore());
      expect(
        () => repo.saveImported('bad.gfont', Uint8List.fromList([1, 2, 3, 4])),
        throwsA(anything),
      );
    });

    test('SettingsRepository roundtrip and tolerant decode', () async {
      final kv = MemoryKv();
      final repo = SettingsRepository(kv: kv);
      final initial = await repo.load();
      expect(initial.themeMode, TsigThemeMode.system);
      expect(initial.seedId, 'gold');

      const next = TsigSettings(
        themeMode: TsigThemeMode.dark,
        seedId: 'jade',
        contrastLevel: 0.5,
        textScale: 1.2,
        reduceMotion: true,
        autoSave: false,
      );
      await repo.save(next);
      final loaded = await repo.load();
      expect(loaded.themeMode, TsigThemeMode.dark);
      expect(loaded.seedId, 'jade');
      expect(loaded.contrastLevel, 0.5);
      expect(loaded.textScale, 1.2);
      expect(loaded.reduceMotion, isTrue);
      expect(loaded.autoSave, isFalse);

      await kv.write(SettingsRepository.storageKey, '{bad json');
      expect((await repo.load()).themeMode, TsigThemeMode.system);

      final clamped = TsigSettings.fromJson({
        'themeMode': 'bogus',
        'seedId': 'not-a-seed',
        'contrastLevel': 9,
        'textScale': 99,
        'reduceMotion': 'yes',
      });
      expect(clamped.themeMode, TsigThemeMode.system);
      expect(clamped.seedId, 'gold');
      expect(clamped.contrastLevel, 1.0);
      expect(clamped.textScale, 1.4);
      expect(clamped.reduceMotion, isFalse);
    });

    test('WorkspaceRepository roundtrip includes page/text spec/profile', () async {
      final kv = MemoryKv();
      final repo = WorkspaceRepository(kv: kv);
      final profile = const MachineProfile(
        name: 'Test Writer',
        firmware: FirmwareFamily.marlin,
        transport: TransportKind.tcp,
        host: '10.0.0.7',
        port: 9000,
        drawFeed: 1234,
        jogFeed: 3456,
      );
      await repo.save(
        text: '点石成金\n第二行',
        page: const PageSpec(widthMm: 300, heightMm: 200, columns: 2, gridCols: 10, gridRows: 8),
        textSpec: const TextSpec(fontSizeMm: 18, lineSpacingMm: 6, align: TextAlignH.center, jitterMm: 0.3),
        optimizeOrder: true,
        profile: profile,
        selectedFontFile: 'demo.gfont',
      );
      final snap = await repo.load();
      expect(snap, isNotNull);
      expect(snap!.text, '点石成金\n第二行');
      expect(snap.page.widthMm, 300);
      expect(snap.page.heightMm, 200);
      expect(snap.page.columns, 2);
      expect(snap.page.gridCols, 10);
      expect(snap.textSpec.fontSizeMm, 18);
      expect(snap.textSpec.align, TextAlignH.center);
      expect(snap.textSpec.jitterMm, 0.3);
      expect(snap.optimizeOrder, isTrue);
      expect(snap.profile.name, 'Test Writer');
      expect(snap.profile.firmware, FirmwareFamily.marlin);
      expect(snap.profile.transport, TransportKind.tcp);
      expect(snap.profile.host, '10.0.0.7');
      expect(snap.profile.port, 9000);
      expect(snap.profile.drawFeed, 1234);
      expect(snap.selectedFontFile, 'demo.gfont');

      await kv.write(WorkspaceRepository.storageKey, '[]');
      expect(await repo.load(), isNull);
    });

    test('ProjectRepository persists, upserts, duplicates and deletes', () async {
      final kv = MemoryKv();
      final repo = ProjectRepository(kv: kv);
      expect(await repo.loadAll(), isEmpty);

      final p1 = TsigProject(
        id: 'p1',
        name: '春联',
        note: '七言',
        text: '春风得意',
        widthMm: 700,
        heightMm: 140,
        fontSizeMm: 34,
        lineSpacingMm: 6,
        letterSpacingMm: 1,
        gridCols: 0,
        gridRows: 0,
        columns: 1,
        alignIndex: 1,
        jitterMm: 0.2,
        jitterRotation: 1.5,
        fontName: '演示',
        updatedAt: DateTime.fromMillisecondsSinceEpoch(1700000000000),
      );
      await repo.upsert(p1);
      final loaded = await repo.loadAll();
      expect(loaded.single.name, '春联');
      expect(loaded.single.text, '春风得意');
      expect(loaded.single.widthMm, 700);
      expect(loaded.single.alignIndex, 1);
      expect(loaded.single.jitterRotation, 1.5);
      expect(loaded.single.updatedAt.millisecondsSinceEpoch, 1700000000000);

      // 编码/解码带换行与竖线、反斜杠。
      final tricky = TsigProject(
        id: 'p2',
        name: 'a|b\\c',
        note: 'line1\nline2',
        text: 'x|y\\z\n第二行',
        widthMm: 210,
        heightMm: 297,
        fontSizeMm: 12,
        lineSpacingMm: 4,
        letterSpacingMm: 0,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(1700000000001),
      );
      await repo.upsert(tricky);
      final both = await repo.loadAll();
      expect(both.length, 2);
      expect(both.firstWhere((p) => p.id == 'p2').name, 'a|b\\c');
      expect(both.firstWhere((p) => p.id == 'p2').note, 'line1\nline2');
      expect(both.firstWhere((p) => p.id == 'p2').text, 'x|y\\z\n第二行');

      await repo.delete('p1');
      expect((await repo.loadAll()).map((p) => p.id), ['p2']);

      await kv.write(ProjectRepository.storageKey, '{broken');
      expect(await repo.loadAll(), isEmpty);
    });
  });

  group('kernel module boot', () {
    test('boots in dependency order and reports', () async {
      final order = <String>[];
      final kernel = Kernel([
        _TestModule('surface.child', layer: ModuleLayer.surface, requires: const ['base.parent'], order: order),
        _TestModule('base.parent', layer: ModuleLayer.base, order: order),
      ]);
      final report = await kernel.boot();
      expect(order, ['base.parent.register', 'surface.child.register', 'base.parent.start', 'surface.child.start']);
      expect(report.order, ['base.parent', 'surface.child']);
      expect(report.diagnostics.length, 4);
    });

    test('rejects missing dependency, duplicates and cycles', () async {
      expect(
        () => Kernel([_TestModule('base.missing', layer: ModuleLayer.base, requires: const ['base.none'])]).boot(),
        throwsA(isA<StateError>()),
      );
      expect(
        () => Kernel([_TestModule('base.dup', layer: ModuleLayer.base), _TestModule('base.dup', layer: ModuleLayer.base)]).boot(),
        throwsA(isA<StateError>()),
      );
      expect(
        () => Kernel([
          _TestModule('domain.one', layer: ModuleLayer.domain, requires: const ['domain.two']),
          _TestModule('domain.two', layer: ModuleLayer.domain, requires: const ['domain.one']),
        ]).boot(),
        throwsA(isA<StateError>()),
      );
      expect(
        () => Kernel([_TestModule('bad', layer: ModuleLayer.base)]).boot(),
        throwsA(isA<StateError>()), // id 不以 layer.name 开头
      );
    });

    test('rolls back started modules when start fails', () async {
      final stopped = <String>[];
      final kernel = Kernel([
        _TestModule('base.ok', layer: ModuleLayer.base, stopped: stopped),
        _TestModule('domain.fail', layer: ModuleLayer.domain, failStart: true, stopped: stopped),
      ]);
      await expectLater(kernel.boot(), throwsA(isA<StateError>()));
      expect(stopped, ['base.ok.stop']);
    });
  });
}

class _TestModule extends TsigModule {
  final String moduleId;
  final ModuleLayer layer;
  final List<String> requires;
  final List<String>? order;
  final bool failStart;
  final List<String>? stopped;

  _TestModule(
    this.moduleId, {
    required this.layer,
    this.requires = const [],
    this.order,
    this.failStart = false,
    this.stopped,
  });

  @override
  ModuleDescriptor get descriptor => ModuleDescriptor(
        id: moduleId,
        layer: layer,
        version: '1.0.0',
        requires: requires,
        description: 'test module $moduleId',
      );

  @override
  Future<void> onRegister(KernelContext context) async {
    order?.add('$moduleId.register');
  }

  @override
  Future<void> onStart() async {
    order?.add('$moduleId.start');
    if (failStart) throw StateError('boom');
  }

  @override
  Future<void> onStop() async {
    stopped?.add('$moduleId.stop');
    order?.add('$moduleId.stop');
  }
}
