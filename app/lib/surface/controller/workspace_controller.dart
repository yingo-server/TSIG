/// L3 交互层 · 创作台工作区控制器。
///
/// 只依赖 L2 领域桥（`DomainBridge`）与自身领域模型；持久化、字库解析、
/// 排版与路径规划分别在 domain / base 层完成。页面只读本控制器或调其方法。
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../../domain/domain_bridge.dart';
import '../types.dart';

class WorkspaceController extends ChangeNotifier {
  final DomainBridge _domain;
  late final DeviceService device = DeviceService(transportFactory: _domain.transportFactory);

  final List<LoadedFont> fonts = [];
  int selectedFontIndex = 0;

  String text = '点石成金\nTSIG · 点石成金';
  PageSpec page = const PageSpec();
  TextSpec textSpec = const TextSpec(fontSizeMm: 14, lineSpacingMm: 4);
  bool optimizeOrder = false;
  MachineProfile profile = const MachineProfile();

  LayoutResult? layout;
  Toolpath? toolpath;
  String? lastError;
  String? lastPersistError;
  bool autoSave = true;
  bool _initialized = false;
  bool _muted = false;
  Timer? _persistTimer;

  WorkspaceController({required DomainBridge domain}) : _domain = domain;

  bool get initialized => _initialized;
  bool get durable => true;

  LoadedFont? get selectedFont =>
      fonts.isEmpty ? null : fonts[selectedFontIndex.clamp(0, fonts.length - 1).toInt()];

  List<GFont> get _orderedFonts {
    if (fonts.isEmpty) return const [];
    final idx = selectedFontIndex.clamp(0, fonts.length - 1).toInt();
    final out = <GFont>[fonts[idx].font];
    for (var i = 0; i < fonts.length; i++) {
      if (i != idx) out.add(fonts[i].font);
    }
    return out;
  }

  Future<void> init() async {
    if (_initialized) return;
    _muted = true;
    await _loadBuiltinFont();
    final imported = await _domain.fonts.loadImported();
    fonts.addAll(imported.fonts);
    if (imported.warnings.isNotEmpty) {
      lastError = imported.warnings.join('；');
    }
    try {
      final snap = await _domain.workspace.load();
      if (snap != null) {
        text = snap.text;
        page = snap.page;
        textSpec = snap.textSpec;
        optimizeOrder = snap.optimizeOrder;
        profile = snap.profile;
        final idx = fonts.indexWhere(
          (f) => f.fileName == snap.selectedFontFile || f.displayName == snap.selectedFontFile,
        );
        if (idx >= 0) selectedFontIndex = idx;
      }
    } catch (e) {
      lastError = '工作区读取失败：$e';
    }
    _initialized = true;
    _muted = false;
    recompute();
  }

  /// 内置字库：从本机奎享雕刻导出的本地字体 + 演示字库（离线可用）。
  static const List<({String asset, String fileName})> kBundledFonts = [
    (asset: 'assets/fonts/kdraw_blood8.gfont', fileName: 'blood8_kvenjoy_blood8.gfont'),
    (asset: 'assets/fonts/kdraw_ruoguo.gfont', fileName: '如果梦万国库_kvenjoy_如果梦.gfont'),
    (asset: 'assets/fonts/kdraw_gantry3500.gfont', fileName: '超连笔快写-3500字_null_gantry.gfont'),
    (asset: 'assets/fonts/kdraw_fangzheng.gfont', fileName: '方正兰亭超细黑体_null_奎享科技.gfont'),
    (asset: 'assets/fonts/tsig_demo.gfont', fileName: 'tsig_demo.gfont'),
  ];

  Future<void> _loadBuiltinFont() async {
    final loaded = <LoadedFont>[];
    final failures = <String>[];
    for (final b in kBundledFonts) {
      try {
        final data = await rootBundle.load(b.asset);
        final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        loaded.add(_domain.fonts.loadBuiltin(bytes, fileName: b.fileName));
      } catch (e) {
        failures.add(b.fileName);
      }
    }
    fonts.removeWhere((f) => f.builtin);
    fonts.insertAll(0, loaded);
    if (loaded.isNotEmpty) selectedFontIndex = 0;
    if (failures.isNotEmpty) {
      lastError = '内置字库加载失败：${failures.join('、')}';
    }
  }

  /// 导入 .gfont / .tfont：解析 → 二进制落盘 → 索引落盘 → 切换为当前字体。
  Future<bool> importFont(String fileName, Uint8List bytes) async {
    try {
      final loaded = await _domain.fonts.saveImported(fileName, bytes);
      fonts.removeWhere((f) => !f.builtin && f.fileName == fileName);
      fonts.add(loaded);
      selectedFontIndex = fonts.length - 1;
      lastError = null;
      recompute();
      _schedulePersist();
      return true;
    } catch (e) {
      lastError = '导入失败：$e';
      notifyListeners();
      return false;
    }
  }

  /// 移除导入字库（内置字库不可移除）。
  Future<bool> removeFont(int index) async {
    if (index < 0 || index >= fonts.length) return false;
    final f = fonts[index];
    if (f.builtin) return false;
    try {
      await _domain.fonts.remove(f.fileName);
      fonts.removeAt(index);
      if (selectedFontIndex >= fonts.length) selectedFontIndex = 0;
      recompute();
      _schedulePersist();
      return true;
    } catch (e) {
      lastError = '移除字库失败：$e';
      notifyListeners();
      return false;
    }
  }

  void selectFont(int index) {
    if (index < 0 || index >= fonts.length) return;
    selectedFontIndex = index;
    recompute();
    _schedulePersist();
  }

  void setText(String value) {
    text = value;
    recompute();
    _schedulePersist();
  }

  void setPage(PageSpec value) {
    page = value;
    recompute();
    _schedulePersist();
  }

  void setTextSpec(TextSpec value) {
    textSpec = value;
    recompute();
    _schedulePersist();
  }

  void setOptimizeOrder(bool value) {
    optimizeOrder = value;
    recompute();
    _schedulePersist();
  }

  void setProfile(MachineProfile value) {
    profile = value;
    recompute();
    _schedulePersist();
  }

  void setAutoSave(bool value) {
    autoSave = value;
    if (value) _schedulePersist();
  }

  void recompute() {
    final ordered = _orderedFonts;
    if (ordered.isEmpty) {
      layout = const LayoutResult(pages: [], missing: [], page: PageSpec());
      toolpath = null;
      notifyListeners();
      return;
    }
    final result = LayoutEngine.layout(
      text: text,
      fonts: ordered,
      page: page,
      spec: textSpec,
    );
    layout = result;
    toolpath = PathPlanner.fromLayout(
      layout: result,
      profile: profile,
      optimizeOrder: optimizeOrder,
    );
    notifyListeners();
  }

  void _schedulePersist() {
    if (_muted || !_initialized || !autoSave) return;
    _persistTimer?.cancel();
    _persistTimer = Timer(const Duration(milliseconds: 350), persist);
  }

  Future<void> persist() async {
    try {
      await _domain.workspace.save(
        text: text,
        page: page,
        textSpec: textSpec,
        optimizeOrder: optimizeOrder,
        profile: profile,
        selectedFontFile: selectedFont?.fileName ?? '',
      );
      lastPersistError = null;
    } catch (e) {
      lastPersistError = '保存失败：$e';
      notifyListeners();
    }
  }

  bool startJob() {
    final path = toolpath;
    if (path == null || path.strokes.isEmpty) {
      lastError = '没有可书写的内容';
      notifyListeners();
      return false;
    }
    device.startJob(path);
    return true;
  }

  List<int> get missingChars => layout?.missing ?? const [];

  @override
  void dispose() {
    _persistTimer?.cancel();
    device.dispose();
    super.dispose();
  }
}
