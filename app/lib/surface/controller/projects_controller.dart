/// L3 交互层 · 作品工程控制器（加载 / 保存 / 删除 / 复制，全部落盘）。
library;

import 'package:flutter/foundation.dart';

import '../../domain/layout/layout_engine.dart';
import '../../domain/projects/project_models.dart';
import '../../domain/projects/project_repository.dart';
import '../../domain/settings/settings_models.dart';
import 'workspace_controller.dart';

class ProjectsController extends ChangeNotifier {
  final ProjectRepository _repo;
  List<TsigProject> _items = const [];
  bool _loaded = false;
  String? _lastError;

  ProjectsController({required ProjectRepository repo}) : _repo = repo;

  List<TsigProject> get items => List.unmodifiable(_items);
  bool get isLoaded => _loaded;
  String? get lastError => _lastError;

  Future<void> load() async {
    try {
      _items = await _repo.loadAll();
      _lastError = null;
    } catch (e) {
      _lastError = '工程读取失败：$e';
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> saveCurrent(WorkspaceController workspace, {String? name}) async {
    final now = DateTime.now();
    final alignIndex = workspace.textSpec.align == TextAlignH.center
        ? 1
        : (workspace.textSpec.align == TextAlignH.right ? 2 : 0);
    final project = TsigProject(
      id: 'p${now.microsecondsSinceEpoch}',
      name: (name == null || name.trim().isEmpty) ? '工程 ${_items.length + 1}' : name.trim(),
      note: '${workspace.text.runes.length} 字符 · ${workspace.page.widthMm.toStringAsFixed(0)} × ${workspace.page.heightMm.toStringAsFixed(0)} mm',
      text: workspace.text,
      widthMm: workspace.page.widthMm,
      heightMm: workspace.page.heightMm,
      fontSizeMm: workspace.textSpec.fontSizeMm,
      lineSpacingMm: workspace.textSpec.lineSpacingMm,
      letterSpacingMm: workspace.textSpec.letterSpacingMm,
      gridCols: workspace.page.gridCols,
      gridRows: workspace.page.gridRows,
      columns: workspace.page.columns,
      alignIndex: alignIndex,
      jitterMm: workspace.textSpec.jitterMm,
      jitterRotation: workspace.textSpec.jitterRotationDeg,
      fontName: workspace.selectedFont?.displayName ?? '',
      updatedAt: now,
    );
    try {
      _items = await _repo.upsert(project);
      _lastError = null;
    } catch (e) {
      _lastError = '工程保存失败：$e';
    }
    notifyListeners();
  }

  Future<void> duplicate(TsigProject project) async {
    final copy = project.copyWith(name: '${project.name} 副本', updatedAt: DateTime.now());
    try {
      _items = await _repo.upsert(TsigProject(
        id: 'p${DateTime.now().microsecondsSinceEpoch}',
        name: copy.name,
        note: copy.note,
        text: copy.text,
        widthMm: copy.widthMm,
        heightMm: copy.heightMm,
        fontSizeMm: copy.fontSizeMm,
        lineSpacingMm: copy.lineSpacingMm,
        letterSpacingMm: copy.letterSpacingMm,
        gridCols: copy.gridCols,
        gridRows: copy.gridRows,
        columns: copy.columns,
        alignIndex: copy.alignIndex,
        jitterMm: copy.jitterMm,
        jitterRotation: copy.jitterRotation,
        fontName: copy.fontName,
        updatedAt: copy.updatedAt,
      ));
      _lastError = null;
    } catch (e) {
      _lastError = '工程复制失败：$e';
    }
    notifyListeners();
  }

  Future<void> delete(String id) async {
    try {
      _items = await _repo.delete(id);
      _lastError = null;
    } catch (e) {
      _lastError = '工程删除失败：$e';
    }
    notifyListeners();
  }
}
