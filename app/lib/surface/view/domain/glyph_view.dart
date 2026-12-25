/// Domain rendering: glyph strokes (not UI chrome — this is font data).
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../domain/font/gfont_models.dart';

class GlyphView extends StatelessWidget {
  final GGlyph? glyph;
  final double size;
  final bool showGuides;
  final bool missingLabel;

  const GlyphView({
    super.key,
    required this.glyph,
    this.size = 96,
    this.showGuides = true,
    this.missingLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: glyph == null
          ? Center(
              child: missingLabel
                  ? Icon(Icons.question_mark, color: scheme.error, size: size * 0.34)
                  : const SizedBox.shrink(),
            )
          : CustomPaint(
              painter: GlyphStrokePainter(glyph: glyph!, color: scheme.onSurface, guideColor: scheme.outlineVariant, showGuides: showGuides),
              child: const SizedBox.expand(),
            ),
    );
  }
}

class GlyphStrokePainter extends CustomPainter {
  final GGlyph glyph;
  final Color color;
  final Color guideColor;
  final bool showGuides;

  GlyphStrokePainter({
    required this.glyph,
    required this.color,
    required this.guideColor,
    this.showGuides = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = glyph.bounds;
    if (bounds == null) return;
    const pad = 8.0;
    final w = math.max(bounds.width, 1e-6);
    final h = math.max(bounds.height, 1e-6);
    final scale = math.min((size.width - pad * 2) / w, (size.height - pad * 2) / h);
    final dx = (size.width - w * scale) / 2 - bounds.minX * scale;
    final dy = (size.height - h * scale) / 2 - bounds.minY * scale;

    if (showGuides) {
      final guide = Paint()
        ..color = guideColor
        ..strokeWidth = 0.8
        ..style = PaintingStyle.stroke;
      final inner = Rect.fromLTWH(pad, pad, size.width - pad * 2, size.height - pad * 2);
      canvas.drawRect(inner, guide);
      canvas.drawLine(Offset(size.width / 2, pad), Offset(size.width / 2, size.height - pad), guide);
      canvas.drawLine(Offset(pad, size.height / 2), Offset(size.width - pad, size.height / 2), guide);
    }

    final paint = Paint()
      ..color = color
      ..strokeWidth = math.max(1.2, size.width / 64)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final stroke in glyph.strokes) {
      if (stroke.points.isEmpty) continue;
      final first = stroke.points.first;
      final path = Path()..moveTo(first.x * scale + dx, first.y * scale + dy);
      for (var i = 1; i < stroke.points.length; i++) {
        final p = stroke.points[i];
        path.lineTo(p.x * scale + dx, p.y * scale + dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant GlyphStrokePainter oldDelegate) {
    return oldDelegate.glyph != glyph || oldDelegate.color != color || oldDelegate.guideColor != guideColor || oldDelegate.showGuides != showGuides;
  }
}

/// Shows a character missing from a font as a dashed placeholder.
class MissingGlyphBox extends StatelessWidget {
  final int codepoint;
  final double size;
  const MissingGlyphBox(this.codepoint, {super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.errorContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.error.withValues(alpha: 0.5)),
      ),
      alignment: Alignment.center,
      child: Text(
        String.fromCharCode(codepoint),
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: scheme.onErrorContainer),
      ),
    );
  }
}
