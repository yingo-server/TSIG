/// gfont domain models. Pure Dart (no Flutter imports) so they can be unit-tested.
library;

class GPoint {
  final double x;
  final double y;
  const GPoint(this.x, this.y);

  GPoint operator +(GPoint o) => GPoint(x + o.x, y + o.y);
  GPoint operator -(GPoint o) => GPoint(x - o.x, y - o.y);
  GPoint operator *(double s) => GPoint(x * s, y * s);

  @override
  String toString() => '(${x.toStringAsFixed(1)}, ${y.toStringAsFixed(1)})';
}

class GBounds {
  final double minX, minY, maxX, maxY;
  const GBounds(this.minX, this.minY, this.maxX, this.maxY);

  double get width => maxX - minX;
  double get height => maxY - minY;
  double get centerX => (minX + maxX) / 2;
  double get centerY => (minY + maxY) / 2;

  static GBounds? fromPoints(Iterable<GPoint> pts) {
    double? minX, minY, maxX, maxY;
    for (final p in pts) {
      minX = minX == null ? p.x : (p.x < minX ? p.x : minX);
      maxX = maxX == null ? p.x : (p.x > maxX ? p.x : maxX);
      minY = minY == null ? p.y : (p.y < minY ? p.y : minY);
      maxY = maxY == null ? p.y : (p.y > maxY ? p.y : maxY);
    }
    if (minX == null) return null;
    return GBounds(minX, minY!, maxX!, maxY!);
  }

  GBounds inflate(double d) => GBounds(minX - d, minY - d, maxX + d, maxY + d);

  @override
  String toString() =>
      '[${minX.toStringAsFixed(1)}, ${minY.toStringAsFixed(1)} → ${maxX.toStringAsFixed(1)}, ${maxY.toStringAsFixed(1)}]';
}

/// One continuous pen-down stroke. Curves are flattened into a polyline on parse.
class GStroke {
  final List<GPoint> points;
  final int bezierCount;
  const GStroke(this.points, {this.bezierCount = 0});
}

class GGlyph {
  final int codepoint;
  final List<GStroke> strokes;
  final int priority;
  final int rawPointCount;
  final int bezierCount;

  const GGlyph({
    required this.codepoint,
    required this.strokes,
    this.priority = 0,
    this.rawPointCount = 0,
    this.bezierCount = 0,
  });

  String get char => codepoint > 0 ? String.fromCharCode(codepoint) : '';

  GBounds? get bounds => GBounds.fromPoints(strokes.expand((s) => s.points));
}

class GFontMeta {
  final int version;
  final String container; // legacy | enjoy
  final String vendor;
  final int fontType;
  final String name;
  final String author;
  final String description;
  final int boundary;
  final int declaredGlyphs;
  final String password;
  final String uuid;

  const GFontMeta({
    required this.version,
    this.container = 'legacy',
    this.vendor = '',
    this.fontType = 0,
    this.name = '',
    this.author = '',
    this.description = '',
    this.boundary = 1000,
    this.declaredGlyphs = 0,
    this.password = '',
    this.uuid = '',
  });

  String get typeName => switch (fontType) {
        0 => '中文2500字库',
        1 => 'none',
        2 => 'English',
        3 => '中文3500字库',
        4 => '中文6900字库',
        _ => 'type $fontType',
      };

  GFontMeta copyWith({
    String? name,
    String? author,
    String? description,
    String? password,
    String? uuid,
  }) =>
      GFontMeta(
        version: version,
        container: container,
        vendor: vendor,
        fontType: fontType,
        name: name ?? this.name,
        author: author ?? this.author,
        description: description ?? this.description,
        boundary: boundary,
        declaredGlyphs: declaredGlyphs,
        password: password ?? this.password,
        uuid: uuid ?? this.uuid,
      );
}

class GFont {
  final GFontMeta meta;
  final Map<int, GGlyph> glyphs;
  final int nonZipped;
  final List<String> warnings;

  const GFont({
    required this.meta,
    required this.glyphs,
    this.nonZipped = 0,
    this.warnings = const [],
  });

  int get length => glyphs.length;
  bool hasChar(int cp) => glyphs.containsKey(cp);
  GGlyph? glyph(int cp) => glyphs[cp];

  /// Characters in [text] that this font cannot draw (deduplicated, in order).
  List<int> missingIn(String text) {
    final seen = <int>{};
    final out = <int>[];
    for (final cp in text.runes) {
      if (cp == 0x20 || cp == 0x0A || cp == 0x0D) continue;
      if (!glyphs.containsKey(cp) && seen.add(cp)) out.add(cp);
    }
    return out;
  }

  /// Average pixel height of glyphs, used for font-size calibration.
  double get medianHeight {
    final hs = glyphs.values
        .map((g) => g.bounds?.height ?? 0)
        .where((h) => h > 0)
        .toList()
      ..sort();
    if (hs.isEmpty) return 1;
    return hs[hs.length ~/ 2];
  }
}
