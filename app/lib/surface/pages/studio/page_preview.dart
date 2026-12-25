import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../domain/layout/layout_engine.dart';

/// Domain preview of a laid-out page (paper, grid, glyph strokes). All colours
/// come from the MD3E [ColorScheme]; no decorative custom drawing.
class PagePreview extends StatelessWidget {
  final LayoutResult result;
  final int pageIndex;
  final bool showGrid;
  final bool showTravel;
  final bool showMargins;

  const PagePreview({
    super.key,
    required this.result,
    this.pageIndex = 0,
    this.showGrid = true,
    this.showTravel = true,
    this.showMargins = true,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pages = result.pages;
    if (pages.isEmpty) {
      return Center(
        child: Text('暂无可预览内容', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
      );
    }
    final idx = pageIndex.clamp(0, pages.length - 1);
    final page = pages[idx];
    final spec = result.page;
    return AspectRatio(
      aspectRatio: spec.widthMm / spec.heightMm,
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(color: scheme.shadow.withValues(alpha: 0.16), blurRadius: 20, offset: const Offset(0, 8)),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: CustomPaint(
          painter: _PagePainter(
            page: page,
            spec: spec,
            showGrid: showGrid && spec.hasGrid,
            showTravel: showTravel,
            showMargins: showMargins,
            ink: scheme.onSurface,
            guide: scheme.outlineVariant,
            grid: scheme.tertiary,
            travel: scheme.primary.withValues(alpha: 0.32),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _PagePainter extends CustomPainter {
  final LayoutPage page;
  final PageSpec spec;
  final bool showGrid;
  final bool showTravel;
  final bool showMargins;
  final Color ink;
  final Color guide;
  final Color grid;
  final Color travel;

  _PagePainter({
    required this.page,
    required this.spec,
    required this.showGrid,
    required this.showTravel,
    required this.showMargins,
    required this.ink,
    required this.guide,
    required this.grid,
    required this.travel,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / spec.widthMm;
    canvas.save();
    canvas.scale(scale);

    if (showMargins) {
      final marginPaint = Paint()
        ..color = guide.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.18;
      canvas.drawRect(
        Rect.fromLTWH(spec.marginLeft, spec.marginTop, spec.contentWidth, spec.contentHeight),
        marginPaint,
      );
    }

    if (showGrid) {
      final gridPaint = Paint()
        ..color = grid.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.16;
      final colW = spec.contentWidth / spec.columns;
      for (var c = 0; c < spec.columns; c++) {
        final left = spec.marginLeft + c * (colW + spec.columnGap);
        final cellW = colW / spec.gridCols;
        final cellH = spec.contentHeight / spec.gridRows;
        for (var i = 0; i <= spec.gridCols; i++) {
          final x = left + i * cellW;
          canvas.drawLine(Offset(x, spec.marginTop), Offset(x, spec.marginTop + spec.contentHeight), gridPaint);
        }
        for (var j = 0; j <= spec.gridRows; j++) {
          final y = spec.marginTop + j * cellH;
          canvas.drawLine(Offset(left, y), Offset(left + colW, y), gridPaint);
        }
      }
    }

    final inkPaint = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.26
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final travelPaint = Paint()
      ..color = travel
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.14;

    Offset? lastEnd;
    for (final pg in page.glyphs) {
      final bounds = pg.glyph.bounds;
      if (bounds == null) continue;
      final cx = pg.x + pg.widthMm / 2;
      final cy = pg.y + pg.heightMm / 2;
      final cosR = math.cos(pg.rotationRad);
      final sinR = math.sin(pg.rotationRad);
      final sx = pg.widthMm / math.max(1e-9, bounds.width * pg.scale);
      final sy = pg.heightMm / math.max(1e-9, bounds.height * pg.scale);

      Offset transform(double gx, double gy) {
        var x = pg.x + (gx - bounds.minX) * pg.scale * sx;
        var y = pg.y + (gy - bounds.minY) * pg.scale * sy;
        if (pg.rotationRad != 0) {
          final dx = x - cx;
          final dy = y - cy;
          x = cx + dx * cosR - dy * sinR;
          y = cy + dx * sinR + dy * cosR;
        }
        return Offset(x, y);
      }

      for (final stroke in pg.glyph.strokes) {
        if (stroke.points.length < 2) continue;
        final first = transform(stroke.points.first.x, stroke.points.first.y);
        if (showTravel && lastEnd != null) {
          canvas.drawLine(lastEnd, first, travelPaint);
        }
        final path = Path()..moveTo(first.dx, first.dy);
        for (var i = 1; i < stroke.points.length; i++) {
          final p = transform(stroke.points[i].x, stroke.points[i].y);
          path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(path, inkPaint);
        lastEnd = transform(stroke.points.last.x, stroke.points.last.y);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PagePainter oldDelegate) {
    return oldDelegate.page != page ||
        oldDelegate.spec != spec ||
        oldDelegate.showGrid != showGrid ||
        oldDelegate.showTravel != showTravel ||
        oldDelegate.showMargins != showMargins ||
        oldDelegate.ink != ink ||
        oldDelegate.guide != guide;
  }
}
