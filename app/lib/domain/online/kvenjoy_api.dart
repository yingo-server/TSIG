/// Kvenjoy / KDraw 在线字库 API（与奎享雕刻 App 同一套服务）。
///
/// 接口来源：KDraw 1.9.2 `NetUtils.asyncLogin` / `LoadFontTask` /
/// `DownloadFontTask`（CI 反编译产物）。
/// - 登录：POST /kvenjoyweb/cgi_bin，body 为 KvenjoyCipher 加密 JSON
/// - 列表：GET /kvenjoyweb/drawsoftdo?act=3&order=0/1/2&page=N[&filter=]
/// - 下载：GET fileUrl（实际路径为服务器返回的完整/相对地址）
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'kvenjoy_cipher.dart';

class KvenjoyFont {
  final String name;
  final int glyphCount;
  final String author;
  final String desc;
  final int version;
  final String fileUrl;
  final String previewUrl;

  const KvenjoyFont({
    required this.name,
    required this.glyphCount,
    required this.author,
    required this.desc,
    required this.version,
    required this.fileUrl,
    required this.previewUrl,
  });

  factory KvenjoyFont.fromJson(Map<String, dynamic> j) => KvenjoyFont(
        name: '${j['name'] ?? ''}',
        glyphCount: j['num'] is num ? (j['num'] as num).toInt() : 0,
        author: '${j['author'] ?? ''}',
        desc: '${j['desc'] ?? ''}',
        version: j['version'] is num ? (j['version'] as num).toInt() : 0,
        fileUrl: '${j['fileUrl'] ?? ''}',
        previewUrl: '${j['previewUrl'] ?? ''}',
      );
}

class KvenjoyException implements Exception {
  final String message;
  const KvenjoyException(this.message);
  @override
  String toString() => message;
}

class KvenjoyPage {
  final int totalPage;
  final List<KvenjoyFont> list;
  const KvenjoyPage(this.totalPage, this.list);
}

class KvenjoyApi {
  static const String defaultHost = 'http://www.kvenjoy.com';

  final String host;
  HttpClient? _client;
  final Map<String, String> _cookies = {};
  bool _loggedIn = false;
  String? username;

  KvenjoyApi({this.host = defaultHost});

  bool get isLoggedIn => _loggedIn;

  HttpClient _http() {
    _client ??= HttpClient()
      ..connectionTimeout = const Duration(seconds: 12)
      ..idleTimeout = const Duration(seconds: 10)
      ..userAgent = 'Mozilla/5.0 (Linux; Android 12) TSIG/0.2.1';
    return _client!;
  }

  void _captureCookies(HttpClientResponse resp) {
    final set = resp.headers['set-cookie'];
    if (set == null) return;
    for (final line in set) {
      final pair = line.split(';').first.trim();
      final idx = pair.indexOf('=');
      if (idx <= 0) continue;
      _cookies[pair.substring(0, idx)] = pair.substring(idx + 1);
    }
  }

  String get _cookieHeader => _cookies.entries.map((e) => '${e.key}=${e.value}').join('; ');

  Future<String> _postRaw(String path, String body) async {
    final req = await _http().postUrl(Uri.parse('$host$path'));
    req.headers.set(HttpHeaders.contentTypeHeader, 'application/json; charset=utf-8');
    req.headers.set(HttpHeaders.acceptHeader, '*/*');
    if (_cookies.isNotEmpty) req.headers.set(HttpHeaders.cookieHeader, _cookieHeader);
    req.add(utf8.encode(body));
    final resp = await req.close().timeout(const Duration(seconds: 15));
    _captureCookies(resp);
    final text = await resp.transform(utf8.decoder).join();
    if (resp.statusCode != 200) {
      throw KvenjoyException('服务错误 ${resp.statusCode}');
    }
    return text;
  }

  Future<Uint8List> _getBytes(String url, {Map<String, String>? query}) async {
    var uri = Uri.parse(url.startsWith('http') ? url : '$host$url');
    if (query != null) {
      uri = uri.replace(queryParameters: {...uri.queryParameters, ...query});
    }
    final req = await _http().getUrl(uri);
    req.headers.set(HttpHeaders.acceptHeader, '*/*');
    if (_cookies.isNotEmpty) req.headers.set(HttpHeaders.cookieHeader, _cookieHeader);
    final resp = await req.close().timeout(const Duration(seconds: 20));
    _captureCookies(resp);
    final bytes = await resp.fold<BytesBuilder>(BytesBuilder(), (b, d) => b..add(d));
    if (resp.statusCode != 200) {
      throw KvenjoyException('网络错误 ${resp.statusCode}');
    }
    return bytes.takeBytes();
  }

  /// 登录 Kvenjoy 账号（与 KDraw App 相同协议）。
  Future<void> login(String uin, String password, {String code = ''}) async {
    final trimmed = uin.trim();
    if (trimmed.isEmpty || trimmed.length > 12) {
      throw const KvenjoyException('账号格式错误');
    }
    final psw = md5.convert(utf8.encode(password.trim())).toString();
    final key = KvenjoyCipher.randomKey();
    final body = KvenjoyCipher.encodeRequest({
      'uin': trimmed,
      'psw': psw,
      'code': code.trim(),
      'act': 'login',
      'platform': 'android',
    }, key);
    final raw = await _postRaw('/kvenjoyweb/cgi_bin', body);
    final decoded = KvenjoyCipher.decodeResponse(raw, key);
    final obj = jsonDecode(decoded);
    if (obj is Map && obj.containsKey('error')) {
      final err = obj['error'];
      throw KvenjoyException(_loginError(err));
    }
    username = trimmed;
    _loggedIn = true;
  }

  String _loginError(Object? code) {
    final s = '$code';
    if (s == '-1') return '账号或密码错误';
    if (s == '-2') return '需要验证码';
    return '登录失败（$s）';
  }

  /// 在线字库列表。order: 0 热门 / 1 点赞 / 2 最新。
  Future<KvenjoyPage> listFonts({int order = 0, int page = 0, String filter = ''}) async {
    if (!_loggedIn) throw const KvenjoyException('请先登录');
    final q = <String, String>{
      'act': '3',
      'order': '$order',
      'page': '$page',
      if (filter.trim().isNotEmpty) 'filter': filter.trim(),
    };
    final bytes = await _getBytes('/kvenjoyweb/drawsoftdo', query: q);
    final text = utf8.decode(bytes);
    dynamic decoded;
    try {
      decoded = jsonDecode(text);
    } catch (_) {
      throw const KvenjoyException('列表格式错误');
    }
    if (decoded is! Map) throw const KvenjoyException('列表格式错误');
    if (decoded.containsKey('error')) throw KvenjoyException('${decoded['error']}');
    final list = decoded['list'];
    final items = <KvenjoyFont>[];
    if (list is List) {
      for (final e in list) {
        if (e is Map) items.add(KvenjoyFont.fromJson(Map<String, dynamic>.from(e)));
      }
    }
    final total = decoded['totalPage'] is num ? (decoded['totalPage'] as num).toInt() : 1;
    return KvenjoyPage(total, items);
  }

  Future<Uint8List> downloadFont(KvenjoyFont font) async {
    if (!_loggedIn) throw const KvenjoyException('请先登录');
    if (font.fileUrl.isEmpty) throw const KvenjoyException('缺少下载地址');
    return _getBytes(font.fileUrl);
  }

  void close() {
    _client?.close(force: true);
    _client = null;
  }
}
