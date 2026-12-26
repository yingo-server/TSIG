/// L2 领域 · 字库仓储：索引持久化 + 二进制存储 + 解析。
library;

import 'dart:convert';
import 'dart:typed_data';

import '../../kernel/contracts.dart';
import 'gfont_codec.dart';
import 'gfont_models.dart';
import 'tfont_codec.dart';

class LoadedFont {
  final String fileName;
  final String displayName;
  final String format; // gfont | tfont
  final GFont font;
  final DateTime loadedAt;
  final bool builtin;
  final String? blobName;

  LoadedFont({
    required this.fileName,
    required this.displayName,
    required this.format,
    required this.font,
    DateTime? loadedAt,
    this.builtin = false,
    this.blobName,
  }) : loadedAt = loadedAt ?? DateTime.now();
}

class FontParseException implements Exception {
  final String message;
  const FontParseException(this.message);
  @override
  String toString() => message;
}

class FontRepository {
  static const String indexKey = 'tsig.fonts.v1';

  final KeyValueStore kv;
  final BlobStore blobs;

  FontRepository({required this.kv, required this.blobs});

  String _safeBlobName(String fileName) {
    final base = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    return '${DateTime.now().millisecondsSinceEpoch}_$base';
  }

  /// 解析任意 gfont / tfont 字节。
  static LoadedFont parseBytes({
    required String fileName,
    required Uint8List bytes,
    bool builtin = false,
    String? blobName,
  }) {
    final isTfont = bytes.length >= 6 &&
        bytes[0] == 0x54 &&
        bytes[1] == 0x46 &&
        bytes[2] == 0x4f &&
        bytes[3] == 0x4e &&
        bytes[4] == 0x54;
    final GFont font;
    final String format;
    if (isTfont || fileName.toLowerCase().endsWith('.tfont')) {
      final tf = TFontCodec.parse(bytes);
      font = TFontCodec.toGFont(tf);
      format = 'tfont';
    } else {
      font = GFontCodec.parse(bytes);
      format = 'gfont';
    }
    if (font.glyphs.isEmpty) {
      throw const FontParseException('字库没有可用的字形');
    }
    return LoadedFont(
      fileName: fileName,
      displayName: font.meta.name.isEmpty ? fileName : font.meta.name,
      format: format,
      font: font,
      builtin: builtin,
      blobName: blobName,
    );
  }

  Future<List<Map<String, dynamic>>> _readIndex() async {
    final raw = await kv.read(indexKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (_) {
      // 损坏的索引不阻断启动；返回空表并保留原始值等待下次写入覆盖。
    }
    return [];
  }

  Future<void> _writeIndex(List<Map<String, dynamic>> entries) async {
    await kv.write(indexKey, jsonEncode(entries));
  }

  /// 加载全部已保存的导入字库。单个字库损坏只跳过该条并记录在 warnings。
  Future<({List<LoadedFont> fonts, List<String> warnings})> loadImported() async {
    final entries = await _readIndex();
    final out = <LoadedFont>[];
    final warnings = <String>[];
    for (final e in entries) {
      final name = e['fileName'] as String? ?? '';
      final blob = e['blobName'] as String? ?? '';
      if (name.isEmpty || blob.isEmpty) continue;
      try {
        final bytes = await blobs.read(blob);
        if (bytes == null) {
          warnings.add('字库文件缺失：$name');
          continue;
        }
        final loaded = parseBytes(fileName: name, bytes: bytes, blobName: blob);
        out.add(loaded);
      } catch (err) {
        warnings.add('字库解析失败：$name → $err');
      }
    }
    return (fonts: out, warnings: warnings);
  }

  /// 保存（或替换同名）导入字库：先写二进制，再更新索引。
  Future<LoadedFont> saveImported(String fileName, Uint8List bytes) async {
    final parsed = parseBytes(fileName: fileName, bytes: bytes);
    final blobName = _safeBlobName(fileName);
    await blobs.write(blobName, bytes);
    final loaded = LoadedFont(
      fileName: fileName,
      displayName: parsed.displayName,
      format: parsed.format,
      font: parsed.font,
      builtin: false,
      blobName: blobName,
    );
    final entries = await _readIndex();
    // 覆盖同名条目，并清理旧二进制。
    final old = entries.where((e) => e['fileName'] == fileName).toList();
    for (final o in old) {
      final oldBlob = o['blobName'] as String?;
      if (oldBlob != null && oldBlob != blobName) {
        await blobs.delete(oldBlob);
      }
    }
    entries.removeWhere((e) => e['fileName'] == fileName);
    entries.add({
      'fileName': fileName,
      'displayName': loaded.displayName,
      'format': loaded.format,
      'blobName': blobName,
      'loadedAt': loaded.loadedAt.millisecondsSinceEpoch,
    });
    await _writeIndex(entries);
    return loaded;
  }

  Future<void> remove(String fileName) async {
    final entries = await _readIndex();
    final target = entries.where((e) => e['fileName'] == fileName).toList();
    for (final t in target) {
      final blob = t['blobName'] as String?;
      if (blob != null) await blobs.delete(blob);
    }
    entries.removeWhere((e) => e['fileName'] == fileName);
    await _writeIndex(entries);
  }

  /// 从资源字节加载内置字库（不写入索引）。
  LoadedFont loadBuiltin(Uint8List bytes, {String fileName = 'tsig_demo.gfont'}) => parseBytes(
        fileName: fileName,
        bytes: bytes,
        builtin: true,
      );
}
