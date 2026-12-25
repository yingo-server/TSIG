/// L1 底座 · 二进制存储实现（应用文档目录 / 内存）。
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../../kernel/contracts.dart';

/// 文件型 BlobStore：`<应用支持目录>/<namespace>/<name>`。
class FileBlobStore implements BlobStore {
  final Directory dir;
  FileBlobStore(this.dir);

  static Future<FileBlobStore> open({String namespace = 'tsig'}) async {
    Directory base;
    try {
      base = await getApplicationSupportDirectory();
    } catch (_) {
      base = Directory.systemTemp;
    }
    final dir = Directory('${base.path}${Platform.pathSeparator}$namespace');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return FileBlobStore(dir);
  }

  File _file(String name) => File('${dir.path}${Platform.pathSeparator}$name');

  @override
  Future<Uint8List?> read(String name) async {
    final f = _file(name);
    if (!await f.exists()) return null;
    return f.readAsBytes();
  }

  @override
  Future<void> write(String name, Uint8List bytes) async {
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final tmp = File('${dir.path}${Platform.pathSeparator}$name.tmp');
    await tmp.writeAsBytes(bytes, flush: true);
    await tmp.rename(_file(name).path);
  }

  @override
  Future<void> delete(String name) async {
    final f = _file(name);
    if (await f.exists()) await f.delete();
  }

  @override
  Future<List<String>> list() async {
    if (!await dir.exists()) return const [];
    final out = <String>[];
    await for (final e in dir.list()) {
      if (e is File) {
        final n = e.uri.pathSegments.last;
        if (!n.endsWith('.tmp')) out.add(n);
      }
    }
    return out;
  }
}

class MemoryBlobStore implements BlobStore {
  final Map<String, Uint8List> _data = {};

  @override
  Future<Uint8List?> read(String name) async => _data[name];

  @override
  Future<void> write(String name, Uint8List bytes) async {
    _data[name] = Uint8List.fromList(bytes);
  }

  @override
  Future<void> delete(String name) async {
    _data.remove(name);
  }

  @override
  Future<List<String>> list() async => _data.keys.toList();
}
