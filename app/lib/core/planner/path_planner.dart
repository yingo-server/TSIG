import 'dart:math' as math;

import '../layout/layout_engine.dart';
import '../protocol/machine_models.dart';

class PathPoint {
  final double x;
  final double y;
  const PathPoint(this.x, this.y);
  double distanceTo(PathPoint o) => math.sqrt((x - o.x) * (x - o.x) + (y - o.y) * (y - o.y));
  @override
  String toString() => '(${x.toStringAsFixed(2)}, ${y.toStringAsFixed(2)})';
}

class Toolpath {
  final List<List<PathPoint>> strokes;
  final double drawLengthMm;
  final double travelLengthMm;
  final double? minX, minY, maxX, maxY;

  const Toolpath({
    required this.strokes,
    required this.drawLengthMm,
    required this.travelLengthMm,
    this.minX,
    this.minY,
    this.maxX,
    this.maxY,
  });

  int get pointCount => strokes.fold(0, (s, p) => s + p.length);

  double get width => (maxX ?? 0) - (minX ?? 0);
  double get height => (maxY ?? 0) - (minY ?? 0);

  /// Seconds, including pen dwell and a simple 0.5 s per-stroke overhead estimate.
  double estimateSeconds(MachineProfile profile, {double startOverhead = 2.0}) {
    final draw = profile.drawFeed <= 0 ? 0.0 : drawLengthMm / profile.drawFeed * 60.0;
    final travel = profile.jogFeed <= 0 ? 0.0 : travelLengthMm / profile.jogFeed * 60.0;
    final dwell = strokes.length * (profile.pen.dwellDownMs + profile.pen.dwellUpMs) / 1000.0;
    final overhead = strokes.length * 0.03 + startOverhead;
    return draw + travel + dwell + overhead;
  }
}

/// Converts a [LayoutResult] into machine-space strokes, with optional path
/// simplification and nearest-neighbour ordering.
class PathPlanner {
  const PathPlanner._();

  static Toolpath fromLayout({
    required LayoutResult layout,
    required MachineProfile profile,
    bool optimizeOrder = false,
    bool reverseWithinGlyph = false,
    double simplifyToleranceMm = 0.02,
  }) {
    final page = layout.page;
    final cx = page.widthMm / 2;
    final cy = page.heightMm / 2;
    final raw = <List<PathPoint>>[];

    for (final lp in layout.pages) {
      for (final pg in lp.glyphs) {
        final gcx = pg.x + pg.widthMm / 2;
        final gcy = pg.y + pg.heightMm / 2;
        final cosR = math.cos(pg.rotationRad);
        final sinR = math.sin(pg.rotationRad);
        final glyphStrokes = <List<PathPoint>>[];
        for (final st in pg.glyph.strokes) {
          if (st.points.isEmpty) continue;
          final pts = <PathPoint>[];
          for (final p in st.points) {
            var x = pg.mapX(p.x);
            var y = pg.mapY(p.y);
            if (pg.rotationRad != 0) {
              final dx = x - gcx;
              final dy = y - gcy;
              x = gcx + dx * cosR - dy * sinR;
              y = gcy + dx * sinR + dy * cosR;
            }
            // Machine geometry: flip around page center, swap axes, offset.
            if (profile.swapXY) {
              final t = x;
              x = y;
              y = t;
            }
            if (profile.invertX) x = page.widthMm - x;
            if (profile.invertY) y = page.heightMm - y;
            x = x - cx + cx + profile.offsetX;
            y = y - cy + cy + profile.offsetY;
            pts.add(PathPoint(x, y));
          }
          final simplified = simplify(pts, simplifyToleranceMm);
          if (simplified.length >= 2) glyphStrokes.add(simplified);
        }
        if (reverseWithinGlyph && glyphStrokes.length > 1) {
          raw.addAll(_nearestOrder(glyphStrokes));
        } else {
          raw.addAll(glyphStrokes);
        }
      }
    }

    final strokes = optimizeOrder ? _nearestOrder(raw) : raw;

    var draw = 0.0;
    var travel = 0.0;
    PathPoint? last;
    for (final s in strokes) {
      if (s.isEmpty) continue;
      if (last != null) travel += last.distanceTo(s.first);
      for (var i = 1; i < s.length; i++) {
        draw += s[i - 1].distanceTo(s[i]);
      }
      last = s.last;
    }

    double? minX, minY, maxX, maxY;
    for (final s in strokes) {
      for (final p in s) {
        minX = minX == null ? p.x : math.min(minX, p.x);
        maxX = maxX == null ? p.x : math.max(maxX, p.x);
        minY = minY == null ? p.y : math.min(minY, p.y);
        maxY = maxY == null ? p.y : math.max(maxY, p.y);
      }
    }

    return Toolpath(
      strokes: strokes,
      drawLengthMm: draw,
      travelLengthMm: travel,
      minX: minX,
      minY: minY,
      maxX: maxX,
      maxY: maxY,
    );
  }

  /// Ramer–Douglas–Peucker simplification.
  static List<PathPoint> simplify(List<PathPoint> pts, double tolerance) {
    if (pts.length <= 2 || tolerance <= 0) return List.of(pts);
    final keep = List<bool>.filled(pts.length, false);
    keep[0] = true;
    keep[pts.length - 1] = true;
    final stack = <(int, int)>[(0, pts.length - 1)];
    while (stack.isNotEmpty) {
      final (a, b) = stack.removeLast();
      var maxD = 0.0;
      var idx = -1;
      for (var i = a + 1; i < b; i++) {
        final d = _pointSegmentDistance(pts[i], pts[a], pts[b]);
        if (d > maxD) {
          maxD = d;
          idx = i;
        }
      }
      if (maxD > tolerance && idx > 0) {
        keep[idx] = true;
        stack.add((a, idx));
        stack.add((idx, b));
      }
    }
    return [
      for (var i = 0; i < pts.length; i++)
        if (keep[i]) pts[i]
    ];
  }

  static double _pointSegmentDistance(PathPoint p, PathPoint a, PathPoint b) {
    final dx = b.x - a.x;
    final dy = b.y - a.y;
    final len2 = dx * dx + dy * dy;
    if (len2 == 0) return p.distanceTo(a);
    var t = ((p.x - a.x) * dx + (p.y - a.y) * dy) / len2;
    t = t.clamp(0.0, 1.0).toDouble();
    final px = a.x + t * dx;
    final py = a.y + t * dy;
    return math.sqrt((p.x - px) * (p.x - px) + (p.y - py) * (p.y - py));
  }

  static List<List<PathPoint>> _nearestOrder(List<List<PathPoint>> input) {
    final remaining = List<List<PathPoint>>.of(input);
    final out = <List<PathPoint>>[];
    PathPoint? cur;
    while (remaining.isNotEmpty) {
      var bestIdx = 0;
      var bestDist = double.infinity;
      var bestReverse = false;
      for (var i = 0; i < remaining.length; i++) {
        final s = remaining[i];
        if (s.isEmpty) continue;
        final dStart = cur == null ? 0.0 : cur.distanceTo(s.first);
        final dEnd = cur == null ? 0.0 : cur.distanceTo(s.last);
        if (dStart < bestDist) {
          bestDist = dStart;
          bestIdx = i;
          bestReverse = false;
        }
        if (dEnd < bestDist) {
          bestDist = dEnd;
          bestIdx = i;
          bestReverse = true;
        }
      }
      final s = remaining.removeAt(bestIdx);
      final ordered = bestReverse ? s.reversed.toList() : s;
      out.add(ordered);
      cur = ordered.last;
    }
    return out;
  }
}
