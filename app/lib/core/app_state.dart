import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import 'device/device_service.dart';
import 'gfont/gfont_codec.dart';
import 'gfont/gfont_models.dart';
import 'layout/layout_engine.dart';
import 'planner/path_planner.dart';
import 'protocol/machine_models.dart';
import 'tfont/tfont_codec.dart';

class LoadedFont {
  final String fileName;
  final String displayName;
  final String format; // gfont | tfont
  final GFont font;
  final DateTime loadedAt;
  final bool builtin;

  LoadedFont({
    required this.fileName,
    required this.displayName,
    required this.format,
    required this.font,
    DateTime? loadedAt,
    this.builtin = false,
  }) : loadedAt = loadedAt ?? DateTime.now();
}

/// Application state shared across the UI. Holds fonts, layout, jobs, machine.
class AppState extends ChangeNotifier {
  final DeviceService device = DeviceService();
  final List<LoadedFont> fonts = [];
  int selectedFontIndex = 0;

  String text = '点石成金\nTransmuting Stone into Gold';
  PageSpec page = const PageSpec();
  TextSpec textSpec = const TextSpec(fontSizeMm: 14, lineSpacingMm: 4);
  bool optimizeOrder = false;
  MachineProfile profile = const MachineProfile();

  LayoutResult? layout;
  Toolpath? toolpath;
  String? lastError;
  bool _initialized = false;

  bool get initialized => _initialized;

  LoadedFont? get selectedFont =>
      fonts.isEmpty ? null : fonts[selectedFontIndex.clamp(0, fonts.length - 1).toInt()];

  List<GFont> get _orderedFonts {
    if (fonts.isEmpty) return const [];
    final idx = selectedFontIndex.clamp(0, fonts.length - 1).toInt();
    final out = <GFont>[fonts[idx].font];
    for (var i = 0; i < fonts.length; i++) {
      if (i != idx) out.add(fonts[i].font);
    }
    return out;
  }

  Future<void> init() async {
    if (_initialized) return;
    // Render immediately with the built-in font; never block runApp() on local
    // storage or platform plugins (some web/test environments never answer).
    await loadBuiltinFont();
    recompute();
    try {
      final prefs = await SharedPreferences.getInstance().timeout(const Duration(seconds: 3));
      final savedText = prefs.getString('tsig.text');
      if (savedText != null && savedText.isNotEmpty) text = savedText;
      final savedProfile = prefs.getString('tsig.profile');
      if (savedProfile != null) {
        profile = MachineProfile.fromJson(jsonDecode(savedProfile) as Map<String, dynamic>);
      }
    } catch (_) {
      // Preferences are optional (e.g. some test environments).
    }
    _initialized = true;
    recompute();
  }

  Future<void> loadBuiltinFont() async {
    try {
      final data = await rootBundle.load('assets/fonts/tsig_demo.gfont');
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      final font = GFontCodec.parse(bytes);
      fonts.removeWhere((f) => f.builtin);
      fonts.insert(
        0,
        LoadedFont(
          fileName: 'tsig_demo.gfont',
          displayName: font.meta.name.isEmpty ? 'TSIG 演示字库' : font.meta.name,
          format: 'gfont',
          font: font,
          builtin: true,
        ),
      );
      selectedFontIndex = 0;
    } catch (e) {
      lastError = '内置演示字库加载失败：$e';
    }
  }

  /// Import a .gfont or .tfont file from bytes (works on web and desktop).
  Future<bool> importFont(String fileName, Uint8List bytes) async {
    try {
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
        lastError = '字库没有可用的字形';
        notifyListeners();
        return false;
      }
      final loaded = LoadedFont(
        fileName: fileName,
        displayName: font.meta.name.isEmpty ? fileName : font.meta.name,
        format: format,
        font: font,
      );
      fonts.add(loaded);
      selectedFontIndex = fonts.length - 1;
      lastError = null;
      recompute();
      return true;
    } catch (e) {
      lastError = '导入失败：$e';
      notifyListeners();
      return false;
    }
  }

  void selectFont(int index) {
    if (index < 0 || index >= fonts.length) return;
    selectedFontIndex = index;
    recompute();
  }

  void setText(String value) {
    text = value;
    recompute();
  }

  void setPage(PageSpec value) {
    page = value;
    recompute();
  }

  void setTextSpec(TextSpec value) {
    textSpec = value;
    recompute();
  }

  void setOptimizeOrder(bool value) {
    optimizeOrder = value;
    recompute();
  }

  void setProfile(MachineProfile value) {
    profile = value;
    recompute();
    notifyListeners();
  }

  void recompute() {
    final ordered = _orderedFonts;
    if (ordered.isEmpty) {
      layout = const LayoutResult(pages: [], missing: [], page: PageSpec());
      toolpath = null;
      notifyListeners();
      return;
    }
    final result = LayoutEngine.layout(
      text: text,
      fonts: ordered,
      page: page,
      spec: textSpec,
    );
    layout = result;
    toolpath = PathPlanner.fromLayout(
      layout: result,
      profile: profile,
      optimizeOrder: optimizeOrder,
    );
    notifyListeners();
  }

  Future<void> persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('tsig.text', text);
      await prefs.setString('tsig.profile', jsonEncode(profile.toJson()));
    } catch (_) {}
  }

  bool startJob() {
    final path = toolpath;
    if (path == null || path.strokes.isEmpty) {
      lastError = '没有可书写的内容';
      notifyListeners();
      return false;
    }
    device.startJob(path);
    return true;
  }

  /// Health report for the selected font against current text.
  List<int> get missingChars => layout?.missing ?? const [];

  @override
  void dispose() {
    device.dispose();
    super.dispose();
  }
}
