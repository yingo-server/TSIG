import 'dart:math' as math;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../core/app_state.dart';
import '../../core/gfont/gfont_models.dart';
import '../../widgets/tsig_widgets.dart';

class FontLabPage extends StatefulWidget {
  const FontLabPage({super.key});

  @override
  State<FontLabPage> createState() => _FontLabPageState();
}

class _FontLabPageState extends State<FontLabPage> {
  final TextEditingController _glyphText = TextEditingController(text: '点石成金TSIG');

  @override
  void dispose() {
    _glyphText.dispose();
    super.dispose();
  }

  Future<void> _importFont() async {
    final state = context.read<AppState>();
    try {
      final file = await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(label: 'gfont / tfont 字库', extensions: ['gfont', 'tfont']),
        ],
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final ok = await state.importFont(file.name, bytes);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ok ? '已导入 ${file.name}' : (state.lastError ?? '导入失败'))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('导入失败：$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);
    final fonts = state.fonts;
    final selected = state.selectedFont;
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 900;
      final list = _buildFontList(context, state);
      final detail = selected == null
          ? const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('还没有字库，点击「导入字库」添加 .gfont / .tfont')))
          : _buildDetail(context, state, selected);
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const TsigIcon(TsigIcons.fontlab, size: 20, color: TsigColors.gold),
                const SizedBox(width: 8),
                Text('字库工坊', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const Spacer(),
                FilledButton.icon(
                  onPressed: _importFont,
                  icon: const TsigIcon(TsigIcons.upload, size: 16),
                  label: const Text('导入字库'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 300, child: list),
                  const SizedBox(width: 14),
                  Expanded(child: detail),
                ],
              )
            else ...[
              list,
              const SizedBox(height: 12),
              detail,
            ],
          ],
        ),
      );
    });
  }

  Widget _buildFontList(BuildContext context, AppState state) {
    final theme = Theme.of(context);
    if (state.fonts.isEmpty) return const SizedBox.shrink();
    return SectionCard(
      title: '字库列表',
      subtitle: '${state.fonts.length} 个已加载（内置演示字库 + 用户导入）',
      icon: TsigIcons.layers,
      child: Column(
        children: [
          for (var i = 0; i < state.fonts.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Material(
                color: i == state.selectedFontIndex
                    ? TsigColors.gold.withValues(alpha: 0.16)
                    : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => context.read<AppState>().selectFont(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    child: Row(
                      children: [
                        IconBadge(i == state.selectedFontIndex ? TsigIcons.family : TsigIcons.layers, size: 34),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(state.fonts[i].displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                              Text(
                                '${state.fonts[i].fileName} · ${state.fonts[i].font.length} 字 · v${state.fonts[i].font.meta.version}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetail(BuildContext context, AppState state, LoadedFont selected) {
    final theme = Theme.of(context);
    final font = selected.font;
    final meta = font.meta;
    final missing = font.missingIn(state.text);
    final unique = state.text.runes.where((c) => c != 0x20 && c != 0x0A && c != 0x0D).toSet();
    final coverage = unique.isEmpty ? 100.0 : (unique.length - missing.length) / unique.length * 100;

    Widget metaRow(String k, String v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 92, child: Text(k, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.55)))),
              Expanded(child: SelectableText(v, style: theme.textTheme.bodyMedium)),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          title: meta.name.isEmpty ? selected.fileName : meta.name,
          subtitle: '${selected.fileName} · ${selected.format} · ${font.length} 字形',
          icon: TsigIcons.fontlab,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusPill('v${meta.version}', color: TsigColors.gold),
                  StatusPill(meta.container, color: TsigColors.jade),
                  StatusPill(meta.typeName, color: const Color(0xFF7FA6C9)),
                  StatusPill('boundary ${meta.boundary}', color: TsigColors.gold),
                  StatusPill('覆盖 ${coverage.toStringAsFixed(1)}%', color: missing.isEmpty ? TsigColors.jade : TsigColors.cinnabar),
                ],
              ),
              const SizedBox(height: 12),
              metaRow('名称', meta.name),
              metaRow('作者', meta.author.isEmpty ? '—' : meta.author),
              metaRow('描述', meta.description.isEmpty ? '—' : meta.description),
              metaRow('vendor', meta.vendor.isEmpty ? '—' : meta.vendor),
              metaRow('声明字数', '${meta.declaredGlyphs}'),
              metaRow('实际字形', '${font.length}'),
              metaRow('密码字段', meta.password.isEmpty ? '—' : meta.password),
              if (meta.uuid.isNotEmpty) metaRow('UUID', meta.uuid),
              if (font.warnings.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: TsigColors.cinnabar.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: TsigColors.cinnabar.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('解析提示', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800, color: TsigColors.cinnabar)),
                      const SizedBox(height: 4),
                      for (final w in font.warnings.take(8))
                        Text('· $w', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: '字形体检',
          subtitle: '按当前书写内容检查缺字与字形',
          icon: TsigIcons.mdiHealth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (missing.isEmpty)
                const Row(
                  children: [
                    Icon(Icons.check_circle_outline, color: TsigColors.jade, size: 18),
                    SizedBox(width: 6),
                    Text('当前内容全部有字，可放心书写。'),
                  ],
                )
              else ...[
                Text('缺少 ${missing.length} 个字符：', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final cp in missing.take(64)) Chip(label: Text(String.fromCharCode(cp))),
                    if (missing.length > 64) Chip(label: Text('+${missing.length - 64}')),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: Text('字形预览（输入文字查看笔画）', style: theme.textTheme.bodySmall)),
                ],
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _glyphText,
                decoration: tsigInput('预览字符', hint: '例如：点石成金 TSIG'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final cp in _glyphText.text.runes.take(12))
                    _GlyphThumb(font: font, codepoint: cp),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GlyphThumb extends StatelessWidget {
  final GFont font;
  final int codepoint;
  const _GlyphThumb({required this.font, required this.codepoint});

  @override
  Widget build(BuildContext context) {
    final glyph = font.glyphs[codepoint];
    final theme = Theme.of(context);
    return Container(
      width: 108,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: TsigColors.gold.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 86,
            height: 86,
            child: glyph == null
                ? Center(
                    child: Text(String.fromCharCode(codepoint),
                        style: const TextStyle(color: TsigColors.cinnabar, fontSize: 28)),
                  )
                : CustomPaint(painter: _GlyphPainter(glyph)),
          ),
          const SizedBox(height: 4),
          Text(
            glyph == null
                ? '缺字 U+${codepoint.toRadixString(16).toUpperCase()}'
                : '${glyph.strokes.length} 笔 · ${glyph.rawPointCount} 点',
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  final GGlyph glyph;
  _GlyphPainter(this.glyph);

  @override
  void paint(Canvas canvas, Size size) {
    final b = glyph.bounds;
    if (b == null) return;
    const pad = 8.0;
    final w = math.max(b.width, 1e-6);
    final h = math.max(b.height, 1e-6);
    final scale = math.min((size.width - pad * 2) / w, (size.height - pad * 2) / h);
    final dx = (size.width - w * scale) / 2 - b.minX * scale;
    final dy = (size.height - h * scale) / 2 - b.minY * scale;
    final paint = Paint()
      ..color = TsigColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final guide = Paint()
      ..color = TsigColors.cinnabar.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas.drawRect(Rect.fromLTWH(pad, pad, size.width - pad * 2, size.height - pad * 2), guide);
    canvas.drawLine(Offset(size.width / 2, pad), Offset(size.width / 2, size.height - pad), guide);
    canvas.drawLine(Offset(pad, size.height / 2), Offset(size.width - pad, size.height / 2), guide);
    for (final st in glyph.strokes) {
      if (st.points.isEmpty) continue;
      final first = st.points.first;
      final path = Path()..moveTo(first.x * scale + dx, first.y * scale + dy);
      for (var i = 1; i < st.points.length; i++) {
        final p = st.points[i];
        path.lineTo(p.x * scale + dx, p.y * scale + dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter oldDelegate) => oldDelegate.glyph != glyph;
}
