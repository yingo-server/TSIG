/// L2 领域 · 作品工程模型（纯数据，不依赖 Flutter UI）。
library;

import '../layout/layout_engine.dart';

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

