/// Projects page — local project manager for TSIG compositions.
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../core/layout/layout_engine.dart';
import '../../data/paper_catalog.dart';
import '../../ui/feedback/tsig_feedback.dart';
import '../../ui/foundation/tsig_buttons.dart';
import '../../ui/foundation/tsig_surface.dart';
import '../../ui/inputs/tsig_inputs.dart';
import '../../ui/tokens/tsig_tokens.dart';
import '../../ui/tokens/tsig_tones.dart';
import '../studio/page_preview.dart';
import '../toolbox/tool_registry.dart';

class TsigProject {
  final String id;
  final String name;
  final String note;
  final String text;
  final double widthMm;
  final double heightMm;
  final double fontSizeMm;
  final double lineSpacingMm;
  final double letterSpacingMm;
  final int gridCols;
  final int gridRows;
  final int columns;
  final int alignIndex;
  final double jitterMm;
  final double jitterRotation;
  final String fontName;
  final DateTime updatedAt;

  const TsigProject({
    required this.id,
    required this.name,
    required this.note,
    required this.text,
    required this.widthMm,
    required this.heightMm,
    required this.fontSizeMm,
    required this.lineSpacingMm,
    required this.letterSpacingMm,
    this.gridCols = 0,
    this.gridRows = 0,
    this.columns = 1,
    this.alignIndex = 0,
    this.jitterMm = 0,
    this.jitterRotation = 0,
    this.fontName = '',
    required this.updatedAt,
  });

  TsigProject copyWith({String? name, String? note, DateTime? updatedAt}) {
    return TsigProject(
      id: id,
      name: name ?? this.name,
      note: note ?? this.note,
      text: text,
      widthMm: widthMm,
      heightMm: heightMm,
      fontSizeMm: fontSizeMm,
      lineSpacingMm: lineSpacingMm,
      letterSpacingMm: letterSpacingMm,
      gridCols: gridCols,
      gridRows: gridRows,
      columns: columns,
      alignIndex: alignIndex,
      jitterMm: jitterMm,
      jitterRotation: jitterRotation,
      fontName: fontName,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get sizeLabel => '${widthMm.toStringAsFixed(0)} × ${heightMm.toStringAsFixed(0)} mm';
  String get alignLabel => alignIndex == 1 ? '居中' : (alignIndex == 2 ? '右对齐' : '左对齐');
  bool get hasGrid => gridCols > 0 && gridRows > 0;

  PageSpec toPage() => PageSpec(
        widthMm: widthMm,
        heightMm: heightMm,
        columns: columns,
        gridCols: gridCols,
        gridRows: gridRows,
        marginLeft: 12,
        marginRight: 12,
        marginTop: 12,
        marginBottom: 12,
      );

  TextSpec toTextSpec() => TextSpec(
        fontSizeMm: fontSizeMm,
        lineSpacingMm: lineSpacingMm,
        letterSpacingMm: letterSpacingMm,
        align: alignIndex == 1 ? TextAlignH.center : (alignIndex == 2 ? TextAlignH.right : TextAlignH.left),
        jitterMm: jitterMm,
        jitterRotationDeg: jitterRotation,
      );

  static String _fmt(double v) => v.toStringAsFixed(2);

  String encode() {
    String esc(String s) => s.replaceAll('\\', '\\\\').replaceAll('\n', '\\n').replaceAll('|', '\\p');
    return [
      'v1',
      id,
      esc(name),
      esc(note),
      esc(text),
      _fmt(widthMm),
      _fmt(heightMm),
      _fmt(fontSizeMm),
      _fmt(lineSpacingMm),
      _fmt(letterSpacingMm),
      '$gridCols',
      '$gridRows',
      '$columns',
      '$alignIndex',
      _fmt(jitterMm),
      _fmt(jitterRotation),
      esc(fontName),
      '${updatedAt.millisecondsSinceEpoch}',
    ].join('|');
  }

  static List<String> _splitEscaped(String s, String delimiter) {
    final out = <String>[];
    final buf = StringBuffer();
    var i = 0;
    while (i < s.length) {
      final ch = s[i];
      if (ch == '\\' && i + 1 < s.length) {
        final next = s[i + 1];
        if (next == 'n') {
          buf.write('\n');
          i += 2;
          continue;
        }
        if (next == 'p') {
          buf.write('|');
          i += 2;
          continue;
        }
        if (next == '\\') {
          buf.write('\\');
          i += 2;
          continue;
        }
      }
      if (ch == delimiter) {
        out.add(buf.toString());
        buf.clear();
        i++;
        continue;
      }
      buf.write(ch);
      i++;
    }
    out.add(buf.toString());
    return out;
  }

  static TsigProject? decode(String raw) {
    try {
      final parts = _splitEscaped(raw, '|');
      if (parts.length < 17 || parts.first != 'v1') return null;
      double d(String s, [double fallback = 0]) => double.tryParse(s) ?? fallback;
      int i(String s, [int fallback = 0]) => int.tryParse(s) ?? fallback;
      return TsigProject(
        id: parts[1],
        name: parts[2],
        note: parts[3],
        text: parts[4],
        widthMm: d(parts[5], 210),
        heightMm: d(parts[6], 297),
        fontSizeMm: d(parts[7], 12),
        lineSpacingMm: d(parts[8], 4),
        letterSpacingMm: d(parts[9], 0),
        gridCols: i(parts[10]),
        gridRows: i(parts[11]),
        columns: i(parts[12], 1),
        alignIndex: i(parts[13]),
        jitterMm: d(parts[14]),
        jitterRotation: d(parts[15]),
        fontName: parts[16],
        updatedAt: DateTime.fromMillisecondsSinceEpoch(i(parts[17], 0)),
      );
    } catch (_) {
      return null;
    }
  }
}

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key});

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  final List<TsigProject> _projects = [];
  final TextEditingController _search = TextEditingController();
  bool _loaded = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final q = _search.text.trim().toLowerCase();
    final filtered = _projects.where((p) => q.isEmpty || p.name.toLowerCase().contains(q) || p.note.toLowerCase().contains(q) || p.text.toLowerCase().contains(q)).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return TsigToolScaffold(
      title: '作品工程',
      subtitle: '${_projects.length} 个本地工程 · ${state.selectedFont?.displayName ?? '未选字体'}',
      icon: Icons.folder_copy_outlined,
      tone: TsigTone.primary,
      maxWidth: 1120,
      actions: [
        TsigFilledButton(label: '保存当前', icon: Icons.save_outlined, size: TsigButtonSize.small, onPressed: () => _saveCurrent(context, state)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigSearchField(
            controller: _search,
            hint: '搜索工程名称、备注或文本…',
            onChanged: (_) => setState(() {}),
            onClear: () {
              _search.clear();
              setState(() {});
            },
          ),
          TsigSpace.vMd,
          Wrap(
            spacing: TsigSpace.sm,
            runSpacing: TsigSpace.sm,
            children: [
              TsigPill('${_projects.length} 工程', tone: TsigTone.primary),
              TsigPill('当前页 ${state.page.widthMm.toStringAsFixed(0)} × ${state.page.heightMm.toStringAsFixed(0)} mm', tone: TsigTone.secondary),
              TsigPill('${state.text.runes.length} 字符', tone: TsigTone.tertiary),
            ],
          ),
          TsigSpace.vLg,
          if (!_loaded)
            TsigCard(
              padding: const EdgeInsets.all(TsigSpace.xl),
              child: Column(
                children: [
                  const LoadingIndicator.contained(),
                  TsigSpace.vMd,
                  Text('正在读取本地工程…', style: Theme.of(context).textTheme.bodyMedium),
                  TsigSpace.vMd,
                  TsigTextButton(label: '初始化', onPressed: () => setState(() => _loaded = true)),
                ],
              ),
            )
          else if (filtered.isEmpty)
            TsigEmptyState(
              icon: Icons.folder_open_outlined,
              title: _projects.isEmpty ? '还没有保存的工程' : '没有匹配的工程',
              body: _projects.isEmpty ? '在创作台调整好版式后，点击「保存当前」把文本、页面与字号存成一个工程。' : '换个关键词搜索。',
              action: _projects.isEmpty
                  ? TsigOutlinedButton(label: '保存当前', icon: Icons.save_outlined, onPressed: () => _saveCurrent(context, state))
                  : null,
            )
          else
            LayoutBuilder(builder: (context, c) {
              final cols = c.maxWidth >= 1000 ? 2 : 1;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: TsigSpace.md,
                  crossAxisSpacing: TsigSpace.md,
                  mainAxisExtent: cols == 1 ? 236 : 218,
                ),
                itemBuilder: (context, i) => _ProjectCard(
                  project: filtered[i],
                  onOpen: () => _open(context, filtered[i]),
                  onDelete: () => _delete(context, filtered[i]),
                  onDuplicate: () => _duplicate(context, filtered[i]),
                ),
              );
            }),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '工程文件说明',
            subtitle: '本地纯文本格式 v1',
            child: TsigKeyValueList(
              items: const [
                ('存储字段', '名称 / 备注 / 文本 / 页面尺寸 / 字号 / 行距 / 字距 / 格子 / 分栏 / 对齐 / 抖动 / 字体名'),
                ('导入导出', '编码为单行 v1 文本，可在设备间复制'),
                ('不保存', '不保存字库二进制；需另行导入字体'),
                ('隐私', '仅保存在当前设备的会话内'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _saveCurrent(BuildContext context, AppState state) {
    final name = '工程 ${_projects.length + 1}';
    final project = TsigProject(
      id: 'p${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      note: '${state.text.runes.length} 字符 · ${state.page.widthMm.toStringAsFixed(0)} × ${state.page.heightMm.toStringAsFixed(0)} mm',
      text: state.text,
      widthMm: state.page.widthMm,
      heightMm: state.page.heightMm,
      fontSizeMm: state.textSpec.fontSizeMm,
      lineSpacingMm: state.textSpec.lineSpacingMm,
      letterSpacingMm: state.textSpec.letterSpacingMm,
      gridCols: state.page.gridCols,
      gridRows: state.page.gridRows,
      columns: state.page.columns,
      alignIndex: state.textSpec.align == TextAlignH.center ? 1 : (state.textSpec.align == TextAlignH.right ? 2 : 0),
      jitterMm: state.textSpec.jitterMm,
      jitterRotation: state.textSpec.jitterRotationDeg,
      fontName: state.selectedFont?.displayName ?? '',
      updatedAt: DateTime.now(),
    );
    setState(() {
      _loaded = true;
      _projects.add(project);
    });
    showTsigSuccess(context, '已保存工程：$name');
  }

  void _open(BuildContext context, TsigProject project) {
    final state = context.read<AppState>();
    state.setText(project.text);
    state.setTextSpec(project.toTextSpec());
    state.setPage(project.toPage());
    showTsigSnack(context, '已载入工程：${project.name}');
  }

  void _duplicate(BuildContext context, TsigProject project) {
    setState(() {
      _projects.add(project.copyWith(name: '${project.name} 副本', updatedAt: DateTime.now()));
    });
    showTsigSnack(context, '已复制：${project.name}');
  }

  Future<void> _delete(BuildContext context, TsigProject project) async {
    final ok = await showTsigConfirmDialog(
      context,
      title: '删除工程',
      message: '删除「${project.name}」后无法恢复。',
      confirmLabel: '删除',
      destructive: true,
      icon: Icons.delete_outline,
    );
    if (ok == true && mounted) {
      setState(() => _projects.removeWhere((p) => p.id == project.id));
      showTsigSnack(context, '已删除：${project.name}');
    }
  }
}

class _ProjectCard extends StatelessWidget {
  final TsigProject project;
  final VoidCallback onOpen;
  final VoidCallback onDelete;
  final VoidCallback onDuplicate;

  const _ProjectCard({
    required this.project,
    required this.onOpen,
    required this.onDelete,
    required this.onDuplicate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final layout = LayoutEngine.layout(
      text: project.text,
      fonts: context.read<AppState>().fonts.map((f) => f.font).toList(),
      page: project.toPage(),
      spec: project.toTextSpec(),
    );
    return TsigCard(
      padding: const EdgeInsets.all(TsigSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(project.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMediumEmphasized),
                    Text(project.note, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              IconButton.outlined(
                tooltip: '复制工程',
                onPressed: onDuplicate,
                icon: const Icon(Icons.copy_outlined),
                visualDensity: VisualDensity.compact,
              ),
              TsigSpace.hXs,
              IconButton.filledTonal(
                tooltip: '载入到创作台',
                onPressed: onOpen,
                icon: const Icon(Icons.open_in_new),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          TsigSpace.vSm,
          Expanded(
            child: ClipRRect(
              borderRadius: TsigShapes.rMd,
              child: PagePreview(result: layout, showGrid: project.hasGrid, showTravel: false, showMargins: false),
            ),
          ),
          TsigSpace.vSm,
          Wrap(
            spacing: TsigSpace.xs,
            runSpacing: TsigSpace.xs,
            children: [
              TsigPill(project.sizeLabel, tone: TsigTone.neutral),
              TsigPill('${project.fontSizeMm.toStringAsFixed(0)} mm', tone: TsigTone.primary),
              if (project.hasGrid) TsigPill('${project.gridCols}×${project.gridRows} 格', tone: TsigTone.secondary),
              if (project.columns > 1) TsigPill('${project.columns} 栏', tone: TsigTone.tertiary),
              TsigPill(project.alignLabel, tone: TsigTone.neutral),
              if (project.fontName.isNotEmpty) TsigPill(project.fontName, tone: TsigTone.tertiary),
            ],
          ),
          TsigSpace.vXs,
          Row(
            children: [
              Icon(Icons.delete_outline, size: TsigSizes.iconXs, color: scheme.onSurfaceVariant),
              TsigSpace.hXs,
              Text(
                '点击删除 · ${project.updatedAt.month}/${project.updatedAt.day} ${project.updatedAt.hour.toString().padLeft(2, '0')}:${project.updatedAt.minute.toString().padLeft(2, '0')}',
                style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const Spacer(),
              TextButton(onPressed: onDelete, child: const Text('删除')),
            ],
          ),
        ],
      ),
    );
  }
}
