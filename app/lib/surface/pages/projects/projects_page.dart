/// Projects page — local project manager for TSIG compositions.
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controller/projects_controller.dart';
import '../../controller/workspace_controller.dart';
import '../../../domain/layout/layout_engine.dart';
import '../../../domain/projects/project_models.dart';
import '../../view/catalogs/paper_catalog.dart';
import '../../view/feedback/tsig_feedback.dart';
import '../../view/foundation/tsig_buttons.dart';
import '../../view/foundation/tsig_surface.dart';
import '../../view/inputs/tsig_inputs.dart';
import '../../view/tokens/tsig_tokens.dart';
import '../../view/tokens/tsig_tones.dart';
import '../studio/page_preview.dart';
import '../toolbox/tool_registry.dart';

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key});

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final projects = context.watch<ProjectsController>();
    final items = projects.items;
    final q = _search.text.trim().toLowerCase();
    final filtered = items.where((p) => q.isEmpty || p.name.toLowerCase().contains(q) || p.note.toLowerCase().contains(q) || p.text.toLowerCase().contains(q)).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return TsigToolScaffold(
      title: '作品工程',
      subtitle: '${items.length} 个本地工程 · ${state.selectedFont?.displayName ?? '未选字体'}',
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
              TsigPill('${items.length} 工程', tone: TsigTone.primary),
              TsigPill('当前页 ${state.page.widthMm.toStringAsFixed(0)} × ${state.page.heightMm.toStringAsFixed(0)} mm', tone: TsigTone.secondary),
              TsigPill('${state.text.runes.length} 字符', tone: TsigTone.tertiary),
            ],
          ),
          TsigSpace.vLg,
          if (!projects.isLoaded)
            const TsigLoadingState(label: '正在读取本地工程…')
          else if (filtered.isEmpty)
            TsigEmptyState(
              icon: Icons.folder_open_outlined,
              title: items.isEmpty ? '还没有保存的工程' : '没有匹配的工程',
              body: items.isEmpty ? '在创作台调整好版式后，点击「保存当前」把文本、页面与字号存成一个工程。' : '换个关键词搜索。',
              action: items.isEmpty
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

  Future<void> _saveCurrent(BuildContext context, WorkspaceController state) async {
    final controller = context.read<ProjectsController>();
    await controller.saveCurrent(state);
    if (!context.mounted) return;
    if (controller.lastError != null) {
      showTsigError(context, controller.lastError!);
    } else {
      showTsigSuccess(context, '已保存到本机工程库');
    }
  }

  void _open(BuildContext context, TsigProject project) {
    final state = context.read<WorkspaceController>();
    state.setText(project.text);
    state.setTextSpec(project.toTextSpec());
    state.setPage(project.toPage());
    showTsigSnack(context, '已载入工程：${project.name}');
  }

  Future<void> _duplicate(BuildContext context, TsigProject project) async {
    await context.read<ProjectsController>().duplicate(project);
    if (!context.mounted) return;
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
      await context.read<ProjectsController>().delete(project.id);
      if (!mounted) return;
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
      fonts: context.read<WorkspaceController>().fonts.map((f) => f.font).toList(),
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
