import 'dart:math' as math;

import '../font/gfont_models.dart';

enum TextAlignH { left, center, right }

class PageSpec {
  final double widthMm;
  final double heightMm;
  final double marginLeft;
  final double marginRight;
  final double marginTop;
  final double marginBottom;
  final int columns;
  final double columnGap;
  final int gridRows;
  final int gridCols;

  const PageSpec({
    this.widthMm = 210,
    this.heightMm = 297,
    this.marginLeft = 18,
    this.marginRight = 18,
    this.marginTop = 20,
    this.marginBottom = 20,
    this.columns = 1,
    this.columnGap = 8,
    this.gridRows = 0,
    this.gridCols = 0,
  });

  bool get hasGrid => gridRows > 0 && gridCols > 0;
  double get contentWidth => widthMm - marginLeft - marginRight;
  double get contentHeight => heightMm - marginTop - marginBottom;

  PageSpec copyWith({
    double? widthMm,
    double? heightMm,
    double? marginLeft,
    double? marginRight,
    double? marginTop,
    double? marginBottom,
    int? columns,
    double? columnGap,
    int? gridRows,
    int? gridCols,
  }) =>
      PageSpec(
        widthMm: widthMm ?? this.widthMm,
        heightMm: heightMm ?? this.heightMm,
        marginLeft: marginLeft ?? this.marginLeft,
        marginRight: marginRight ?? this.marginRight,
        marginTop: marginTop ?? this.marginTop,
        marginBottom: marginBottom ?? this.marginBottom,
        columns: columns ?? this.columns,
        columnGap: columnGap ?? this.columnGap,
        gridRows: gridRows ?? this.gridRows,
        gridCols: gridCols ?? this.gridCols,
      );

  Map<String, dynamic> toJson() => {
        'widthMm': widthMm,
        'heightMm': heightMm,
        'marginLeft': marginLeft,
        'marginRight': marginRight,
        'marginTop': marginTop,
        'marginBottom': marginBottom,
        'columns': columns,
        'columnGap': columnGap,
        'gridRows': gridRows,
        'gridCols': gridCols,
      };

  factory PageSpec.fromJson(Map<String, dynamic> j) => PageSpec(
        widthMm: (j['widthMm'] as num?)?.toDouble() ?? 210,
        heightMm: (j['heightMm'] as num?)?.toDouble() ?? 297,
        marginLeft: (j['marginLeft'] as num?)?.toDouble() ?? 18,
        marginRight: (j['marginRight'] as num?)?.toDouble() ?? 18,
        marginTop: (j['marginTop'] as num?)?.toDouble() ?? 20,
        marginBottom: (j['marginBottom'] as num?)?.toDouble() ?? 20,
        columns: (j['columns'] as num?)?.toInt() ?? 1,
        columnGap: (j['columnGap'] as num?)?.toDouble() ?? 8,
        gridRows: (j['gridRows'] as num?)?.toInt() ?? 0,
        gridCols: (j['gridCols'] as num?)?.toInt() ?? 0,
      );
}

class TextSpec {
  final double fontSizeMm;
  final double lineSpacingMm;
  final double letterSpacingMm;
  final TextAlignH align;
  final double jitterMm;
  final double jitterRotationDeg;
  final int randomSeed;
  final double glyphScaleX;
  final double glyphScaleY;

  const TextSpec({
    this.fontSizeMm = 12,
    this.lineSpacingMm = 3,
    this.letterSpacingMm = 0,
    this.align = TextAlignH.left,
    this.jitterMm = 0,
    this.jitterRotationDeg = 0,
    this.randomSeed = 20261220,
    this.glyphScaleX = 1,
    this.glyphScaleY = 1,
  });

  TextSpec copyWith({
    double? fontSizeMm,
    double? lineSpacingMm,
    double? letterSpacingMm,
    TextAlignH? align,
    double? jitterMm,
    double? jitterRotationDeg,
    int? randomSeed,
    double? glyphScaleX,
    double? glyphScaleY,
  }) =>
      TextSpec(
        fontSizeMm: fontSizeMm ?? this.fontSizeMm,
        lineSpacingMm: lineSpacingMm ?? this.lineSpacingMm,
        letterSpacingMm: letterSpacingMm ?? this.letterSpacingMm,
        align: align ?? this.align,
        jitterMm: jitterMm ?? this.jitterMm,
        jitterRotationDeg: jitterRotationDeg ?? this.jitterRotationDeg,
        randomSeed: randomSeed ?? this.randomSeed,
        glyphScaleX: glyphScaleX ?? this.glyphScaleX,
        glyphScaleY: glyphScaleY ?? this.glyphScaleY,
      );

  Map<String, dynamic> toJson() => {
        'fontSizeMm': fontSizeMm,
        'lineSpacingMm': lineSpacingMm,
        'letterSpacingMm': letterSpacingMm,
        'align': align.name,
        'jitterMm': jitterMm,
        'jitterRotationDeg': jitterRotationDeg,
        'randomSeed': randomSeed,
        'glyphScaleX': glyphScaleX,
        'glyphScaleY': glyphScaleY,
      };

  factory TextSpec.fromJson(Map<String, dynamic> j) => TextSpec(
        fontSizeMm: (j['fontSizeMm'] as num?)?.toDouble() ?? 12,
        lineSpacingMm: (j['lineSpacingMm'] as num?)?.toDouble() ?? 3,
        letterSpacingMm: (j['letterSpacingMm'] as num?)?.toDouble() ?? 0,
        align: TextAlignH.values.firstWhere(
          (e) => e.name == j['align'],
          orElse: () => TextAlignH.left,
        ),
        jitterMm: (j['jitterMm'] as num?)?.toDouble() ?? 0,
        jitterRotationDeg: (j['jitterRotationDeg'] as num?)?.toDouble() ?? 0,
        randomSeed: (j['randomSeed'] as num?)?.toInt() ?? 20261220,
        glyphScaleX: (j['glyphScaleX'] as num?)?.toDouble() ?? 1,
        glyphScaleY: (j['glyphScaleY'] as num?)?.toDouble() ?? 1,
      );
}

class PlacedGlyph {
  final GGlyph glyph;
  final double x;
  final double y;
  final double scale;
  final double rotationRad;
  final double widthMm;
  final double heightMm;
  final int fontIndex;

  const PlacedGlyph({
    required this.glyph,
    required this.x,
    required this.y,
    required this.scale,
    this.rotationRad = 0,
    required this.widthMm,
    required this.heightMm,
    this.fontIndex = 0,
  });

  /// Absolute placement of a font-space point (unrotated).
  double mapX(double gx) {
    final b = glyph.bounds;
    if (b == null) return x;
    return x + (gx - b.minX) * scale * (widthMm / math.max(1e-9, b.width * scale));
  }

  double mapY(double gy) {
    final b = glyph.bounds;
    if (b == null) return y;
    return y + (gy - b.minY) * scale * (heightMm / math.max(1e-9, b.height * scale));
  }
}

class LayoutPage {
  final int index;
  final List<PlacedGlyph> glyphs;
  LayoutPage(this.index, this.glyphs);
}

class LayoutResult {
  final List<LayoutPage> pages;
  final List<int> missing;
  final PageSpec page;

  const LayoutResult({required this.pages, required this.missing, required this.page});

  int get glyphCount => pages.fold(0, (s, p) => s + p.glyphs.length);
}

class _FoundGlyph {
  final GFont font;
  final GGlyph glyph;
  final int fontIndex;
  _FoundGlyph(this.font, this.glyph, this.fontIndex);
}

/// Text → page layout. Uses the first font that contains each codepoint.
class LayoutEngine {
  const LayoutEngine._();

  static _FoundGlyph? _find(List<GFont> fonts, int cp) {
    for (var i = 0; i < fonts.length; i++) {
      final g = fonts[i].glyphs[cp];
      if (g != null) return _FoundGlyph(fonts[i], g, i);
    }
    return null;
  }

  static LayoutResult layout({
    required String text,
    required List<GFont> fonts,
    required PageSpec page,
    required TextSpec spec,
  }) {
    if (fonts.isEmpty || text.isEmpty) {
      return LayoutResult(pages: [LayoutPage(0, [])], missing: const [], page: page);
    }
    final rng = math.Random(spec.randomSeed);
    final pages = <LayoutPage>[];
    var current = <PlacedGlyph>[];
    pages.add(LayoutPage(0, current));
    final missing = <int>{};

    final contentW = page.contentWidth;
    final contentH = page.contentHeight;
    final columns = page.columns < 1 ? 1 : page.columns;
    final colW = (contentW - page.columnGap * (columns - 1)) / columns;
    var col = 0;
    var cursorX = 0.0;
    var cursorY = 0.0;
    final lineHeight = spec.fontSizeMm + spec.lineSpacingMm;

    double colLeft() => page.marginLeft + col * (colW + page.columnGap);

    void newPage() {
      current = <PlacedGlyph>[];
      pages.add(LayoutPage(pages.length, current));
      col = 0;
      cursorX = 0;
      cursorY = 0;
    }

    void newColumn() {
      col++;
      if (col >= columns) {
        newPage();
      } else {
        cursorX = 0;
        cursorY = 0;
      }
    }

    PlacedGlyph makePlaced(_FoundGlyph found, double left, double top, double scale) {
      final b = found.glyph.bounds!;
      final w = b.width * scale * spec.glyphScaleX;
      final h = b.height * scale * spec.glyphScaleY;
      final jx = spec.jitterMm == 0 ? 0.0 : (rng.nextDouble() * 2 - 1) * spec.jitterMm;
      final jy = spec.jitterMm == 0 ? 0.0 : (rng.nextDouble() * 2 - 1) * spec.jitterMm;
      final rot = spec.jitterRotationDeg == 0
          ? 0.0
          : (rng.nextDouble() * 2 - 1) * spec.jitterRotationDeg * math.pi / 180;
      return PlacedGlyph(
        glyph: found.glyph,
        x: left + jx,
        y: top + jy,
        scale: scale,
        rotationRad: rot,
        widthMm: w,
        heightMm: h,
        fontIndex: found.fontIndex,
      );
    }

    // ---- Grid mode (田字格 / 米字格 paper) ---------------------------------
    if (page.hasGrid) {
      final cellW = colW / page.gridCols;
      final cellH = contentH / page.gridRows;
      var row = 0;
      var c = 0;
      for (final cp in text.runes) {
        if (cp == 0x0A || cp == 0x0D) {
          row++;
          c = 0;
        } else if (cp == 0x20) {
          c++;
        } else {
          final found = _find(fonts, cp);
          if (found == null) {
            missing.add(cp);
            c++;
          } else {
            final scale = spec.fontSizeMm / found.font.meta.boundary;
            final b = found.glyph.bounds;
            if (b != null) {
              final w = b.width * scale;
              final h = b.height * scale;
              final left = colLeft() + c * cellW + (cellW - w) / 2;
              final top = page.marginTop + row * cellH + (cellH - h) / 2;
              current.add(makePlaced(found, left, top, scale));
            }
            c++;
          }
        }
        if (c >= page.gridCols) {
          c = 0;
          row++;
        }
        if (row >= page.gridRows) {
          row = 0;
          c = 0;
          newPage();
        }
      }
      if (current.isEmpty && pages.length > 1) pages.removeLast();
      return LayoutResult(pages: pages, missing: missing.toList(), page: page);
    }

    // ---- Flow mode ---------------------------------------------------------
    var lineGlyphs = <PlacedGlyph>[];
    var lineWidth = 0.0;

    void flushLine({bool force = false}) {
      if (lineGlyphs.isNotEmpty) {
        final offset = switch (spec.align) {
          TextAlignH.left => 0.0,
          TextAlignH.center => math.max(0.0, (colW - lineWidth) / 2),
          TextAlignH.right => math.max(0.0, colW - lineWidth),
        };
        for (final g in lineGlyphs) {
          current.add(offset == 0
              ? g
              : PlacedGlyph(
                  glyph: g.glyph,
                  x: g.x + offset,
                  y: g.y,
                  scale: g.scale,
                  rotationRad: g.rotationRad,
                  widthMm: g.widthMm,
                  heightMm: g.heightMm,
                  fontIndex: g.fontIndex,
                ));
        }
      }
      lineGlyphs = [];
      lineWidth = 0;
      cursorX = 0;
      cursorY += lineHeight;
      if (!force && cursorY + spec.fontSizeMm > contentH + 0.01) {
        newColumn();
      }
    }

    for (final cp in text.runes) {
      if (cp == 0x0A || cp == 0x0D) {
        flushLine();
        continue;
      }
      if (cp == 0x20) {
        final adv = spec.fontSizeMm * 0.35 + spec.letterSpacingMm;
        if (cursorX + adv > colW && cursorX > 0) flushLine();
        cursorX += adv;
        lineWidth = cursorX;
        continue;
      }
      final found = _find(fonts, cp);
      if (found == null) {
        missing.add(cp);
        final adv = spec.fontSizeMm * 0.8 + spec.letterSpacingMm;
        if (cursorX + adv > colW && cursorX > 0) flushLine();
        cursorX += adv;
        lineWidth = cursorX;
        continue;
      }
      final scale = spec.fontSizeMm / found.font.meta.boundary;
      final b = found.glyph.bounds;
      if (b == null) continue;
      final w = b.width * scale * spec.glyphScaleX;
      final h = b.height * scale * spec.glyphScaleY;
      if (cursorX > 0 && cursorX + w > colW + 0.01) {
        flushLine();
      }
      final top = page.marginTop + cursorY + (spec.fontSizeMm - h) / 2;
      lineGlyphs.add(makePlaced(found, colLeft() + cursorX, top, scale));
      cursorX += w + spec.letterSpacingMm;
      lineWidth = cursorX;
    }
    if (lineGlyphs.isNotEmpty) flushLine(force: true);
    // Drop trailing empty pages.
    while (pages.length > 1 && pages.last.glyphs.isEmpty) {
      pages.removeLast();
    }
    return LayoutResult(pages: pages, missing: missing.toList(), page: page);
  }
}
