/// TSIG paper catalog — used by the paper tool and the studio page sheet.
library;

class TsigPaper {
  final String id;
  final String name;
  final double widthMm;
  final double heightMm;
  final String category;
  final String note;

  const TsigPaper(this.id, this.name, this.widthMm, this.heightMm, this.category, this.note);

  double get aspect => widthMm / heightMm;
  double get areaCm2 => widthMm * heightMm / 100;
  bool get isLandscape => widthMm > heightMm;

  String get sizeLabel {
    String fmt(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
    return '${fmt(widthMm)} × ${fmt(heightMm)} mm';
  }
}

const List<TsigPaper> kTsigPapers = [
  TsigPaper('p001', 'ISO A0', 841, 1189, 'ISO', '标准印刷纸'),
  TsigPaper('p002', 'ISO A1', 594, 841, 'ISO', '标准印刷纸'),
  TsigPaper('p003', 'ISO A2', 420, 594, 'ISO', '标准印刷纸'),
  TsigPaper('p004', 'ISO A3', 297, 420, 'ISO', '标准印刷纸'),
  TsigPaper('p005', 'ISO A4', 210, 297, 'ISO', '标准印刷纸'),
  TsigPaper('p006', 'ISO A5', 148, 210, 'ISO', '标准印刷纸'),
  TsigPaper('p007', 'ISO A6', 105, 148, 'ISO', '标准印刷纸'),
  TsigPaper('p008', 'ISO A7', 74, 105, 'ISO', '标准印刷纸'),
  TsigPaper('p009', 'ISO A8', 52, 74, 'ISO', '标准印刷纸'),
  TsigPaper('p010', 'ISO B0', 1000, 1414, 'ISO', ''),
  TsigPaper('p011', 'ISO B1', 707, 1000, 'ISO', ''),
  TsigPaper('p012', 'ISO B2', 500, 707, 'ISO', ''),
  TsigPaper('p013', 'ISO B3', 353, 500, 'ISO', ''),
  TsigPaper('p014', 'ISO B4', 250, 353, 'ISO', ''),
  TsigPaper('p015', 'ISO B5', 176, 250, 'ISO', ''),
  TsigPaper('p016', 'ISO B6', 125, 176, 'ISO', ''),
  TsigPaper('p017', 'ISO B7', 88, 125, 'ISO', ''),
  TsigPaper('p018', 'ISO C0', 917, 1297, 'ISO', '信封系列'),
  TsigPaper('p019', 'ISO C1', 648, 917, 'ISO', '信封系列'),
  TsigPaper('p020', 'ISO C2', 458, 648, 'ISO', '信封系列'),
  TsigPaper('p021', 'ISO C3', 324, 458, 'ISO', '信封系列'),
  TsigPaper('p022', 'ISO C4', 229, 324, 'ISO', '信封系列'),
  TsigPaper('p023', 'ISO C5', 162, 229, 'ISO', '信封系列'),
  TsigPaper('p024', 'ISO C6', 114, 162, 'ISO', '信封系列'),
  TsigPaper('p025', 'ISO C7', 81, 114, 'ISO', '信封系列'),
  TsigPaper('p026', 'Letter', 215.9, 279.4, '北美', ''),
  TsigPaper('p027', 'Legal', 215.9, 355.6, '北美', ''),
  TsigPaper('p028', 'Tabloid', 279.4, 431.8, '北美', ''),
  TsigPaper('p029', 'Executive', 184.2, 266.7, '北美', ''),
  TsigPaper('p030', 'Half Letter', 139.7, 215.9, '北美', ''),
  TsigPaper('p031', 'Index Card 3×5', 76.2, 127, '北美', ''),
  TsigPaper('p032', 'Index Card 4×6', 101.6, 152.4, '北美', ''),
  TsigPaper('p033', '16K 大度', 185, 260, '中文开本', ''),
  TsigPaper('p034', '16K 正度', 195, 270, '中文开本', ''),
  TsigPaper('p035', '32K 大度', 140, 203, '中文开本', ''),
  TsigPaper('p036', '32K 正度', 130, 184, '中文开本', ''),
  TsigPaper('p037', '64K', 92, 126, '中文开本', ''),
  TsigPaper('p038', '大8K', 260, 370, '中文开本', ''),
  TsigPaper('p039', '8K', 270, 390, '中文开本', ''),
  TsigPaper('p040', '稿纸 20×20', 190, 265, '中文开本', ''),
  TsigPaper('p041', '试卷 8K', 297, 420, '中文开本', ''),
  TsigPaper('p042', '信纸（竖）', 140, 210, '创作', ''),
  TsigPaper('p043', '信笺（横）', 210, 140, '创作', ''),
  TsigPaper('p044', '明信片', 148, 100, '创作', ''),
  TsigPaper('p045', '明信片（竖）', 100, 148, '创作', ''),
  TsigPaper('p046', '请柬', 148, 100, '创作', ''),
  TsigPaper('p047', '请柬（大方）', 180, 120, '创作', ''),
  TsigPaper('p048', '奖状（横）', 297, 210, '创作', ''),
  TsigPaper('p049', '奖状（竖）', 210, 297, '创作', ''),
  TsigPaper('p050', '证书（横）', 420, 297, '创作', ''),
  TsigPaper('p051', '证书（竖）', 297, 420, '创作', ''),
  TsigPaper('p052', '封面卡', 105, 148, '创作', ''),
  TsigPaper('p053', '菜单', 210, 297, '创作', ''),
  TsigPaper('p054', '座位牌', 100, 50, '创作', ''),
  TsigPaper('p055', '桌卡', 210, 100, '创作', ''),
  TsigPaper('p056', '信封（小）', 176, 110, '创作', ''),
  TsigPaper('p057', '信封（中）', 220, 110, '创作', ''),
  TsigPaper('p058', '信封（大）', 324, 229, '创作', ''),
  TsigPaper('p059', '长条信封', 220, 105, '创作', ''),
  TsigPaper('p060', '春联 · 四尺单联', 34, 138, '书法', ''),
  TsigPaper('p061', '春联 · 三尺单联', 32, 120, '书法', ''),
  TsigPaper('p062', '春联 · 小联', 20, 110, '书法', ''),
  TsigPaper('p063', '春联 · 横批', 70, 20, '书法', ''),
  TsigPaper('p064', '春联 · 七言', 24, 120, '书法', ''),
  TsigPaper('p065', '斗方 · 福', 40, 40, '书法', ''),
  TsigPaper('p066', '斗方 · 大福', 60, 60, '书法', ''),
  TsigPaper('p067', '斗方 · 小福', 30, 30, '书法', ''),
  TsigPaper('p068', '书签', 5, 15, '书法', ''),
  TsigPaper('p069', '书签 · 宽', 7, 20, '书法', ''),
  TsigPaper('p070', '团扇', 30, 30, '书法', ''),
  TsigPaper('p071', '折扇面', 60, 20, '书法', ''),
  TsigPaper('p072', '宣纸 · 四尺三开', 69, 138, '书法', ''),
  TsigPaper('p073', '宣纸 · 四尺对开', 69, 69, '书法', ''),
  TsigPaper('p074', '宣纸 · 四尺整张', 138, 69, '书法', ''),
  TsigPaper('p075', '宣纸 · 六尺整张', 180, 97, '书法', ''),
  TsigPaper('p076', '宣纸 · 斗方', 69, 69, '书法', ''),
  TsigPaper('p077', '卷轴', 30, 120, '书法', ''),
  TsigPaper('p078', '册页', 32, 22, '书法', ''),
  TsigPaper('p079', '经折装', 24, 12, '书法', ''),
  TsigPaper('p080', '名片', 90, 54, '商业', ''),
  TsigPaper('p081', '名片（美式）', 89, 51, '商业', ''),
  TsigPaper('p082', '标签 100×70', 100, 70, '商业', ''),
  TsigPaper('p083', '标签 70×40', 70, 40, '商业', ''),
  TsigPaper('p084', '标签 50×30', 50, 30, '商业', ''),
  TsigPaper('p085', '吊牌 60×120', 60, 120, '商业', ''),
  TsigPaper('p086', '吊牌 40×80', 40, 80, '商业', ''),
  TsigPaper('p087', '包装盒面 100×100', 100, 100, '商业', ''),
  TsigPaper('p088', 'CD 封套', 125, 125, '商业', ''),
  TsigPaper('p089', 'A4 三折页', 99, 210, '商业', ''),
  TsigPaper('p090', 'Kindle 6"', 90, 120, '设备', ''),
  TsigPaper('p091', 'iPad 10.2"', 162, 216, '设备', ''),
  TsigPaper('p092', 'iPad Pro 12.9"', 197, 263, '设备', ''),
  TsigPaper('p093', 'Binder A5 6 孔', 148, 210, '设备', ''),
];

const List<String> kTsigPaperCategories = ['全部', 'ISO', '北美', '中文开本', '创作', '书法', '商业', '设备'];
