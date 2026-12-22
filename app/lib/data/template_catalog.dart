/// TSIG template catalog — content, page size, typography and grid presets.
library;

class TsigTemplate {
  final String id;
  final String name;
  final String category;
  final String text;
  final double widthMm;
  final double heightMm;
  final double fontSize;
  final double lineSpacing;
  final int gridCols;
  final int gridRows;
  final int align; // 0 left, 1 center, 2 right
  final String note;

  const TsigTemplate(
    this.id,
    this.name,
    this.category,
    this.text,
    this.widthMm,
    this.heightMm,
    this.fontSize,
    this.lineSpacing,
    this.gridCols,
    this.gridRows,
    this.align,
    this.note,
  );

  bool get hasGrid => gridCols > 0 && gridRows > 0;
  String get sizeLabel => '${widthMm.toStringAsFixed(0)} × ${heightMm.toStringAsFixed(0)} mm';
  String get alignLabel => align == 1 ? '居中' : align == 2 ? '右对齐' : '左对齐';
}

const List<String> kTsigTemplateCategories = ['全部', '演示', '书法', '信札', '请柬', '奖状', '练字', '卡片', '办公', '商业'];

const List<TsigTemplate> kTsigTemplates = [
  TsigTemplate('t001', '点石成金 · 演示', '演示', '点石成金\nTransmuting Stone into Gold', 210, 297, 14, 4, 0, 0, 0, '品牌主文案'),
  TsigTemplate('t002', '斗方 · 福', '书法', '福', 40, 40, 26, 0, 1, 1, 1, '单字斗方，居中'),
  TsigTemplate('t003', '春联 · 七言上联', '书法', '春风得意马蹄疾', 24, 120, 13, 0, 0, 0, 1, '竖排单联'),
  TsigTemplate('t004', '春联 · 七言下联', '书法', '一日看尽长安花', 24, 120, 13, 0, 0, 0, 1, '竖排单联'),
  TsigTemplate('t005', '春联 · 横批', '书法', '万象更新', 70, 20, 14, 0, 0, 0, 1, '四字横批'),
  TsigTemplate('t006', '信笺 · 见字如面', '信札', '见字如面：\n\n\n\n顺颂时祺。', 140, 210, 10, 6, 0, 0, 0, '竖版信纸'),
  TsigTemplate('t007', '信笺 · 给未来的自己', '信札', '写给未来的自己：\n\n\n\n愿你仍有赤子之心。', 140, 210, 9, 6, 0, 0, 0, '竖版信纸'),
  TsigTemplate('t008', '请柬 · 雅集', '请柬', '谨定于\n公历二〇二六年十二月二十日\n举行雅集\n敬请光临', 148, 100, 8, 3, 0, 0, 1, '横版请柬'),
  TsigTemplate('t009', '请柬 · 婚礼', '请柬', '吾家有喜\n谨定于公历二〇二六年\n十二月二十日举行婚礼\n敬备喜酌 恭候光临', 148, 100, 7, 3, 0, 0, 1, '横版请柬'),
  TsigTemplate('t010', '奖状 · 通用', '奖状', '奖 状\n\n\n特发此状，以资鼓励。', 297, 210, 16, 8, 0, 0, 1, '横版奖状'),
  TsigTemplate('t011', '奖状 · 书法比赛', '奖状', '奖 状\n\n同学：\n在书法比赛中表现优异，特发此状。', 297, 210, 14, 8, 0, 0, 1, '横版奖状'),
  TsigTemplate('t012', '田字格 · 练字', '练字', '永和九年岁在癸丑', 185, 260, 16, 3, 10, 8, 1, '田字格'),
  TsigTemplate('t013', '米字格 · 练字', '练字', '天地玄黄宇宙洪荒', 185, 260, 16, 3, 10, 8, 1, '米字格'),
  TsigTemplate('t014', '作文纸 · 20×20', '练字', '', 190, 265, 7, 0, 20, 20, 0, '空白作文纸'),
  TsigTemplate('t015', '明信片 · 正面', '卡片', '收件人：\n地址：\n邮编：', 148, 100, 7, 4, 0, 0, 0, '横版'),
  TsigTemplate('t016', '明信片 · 背面', '卡片', '见字如面。\n\n愿你一切安好。', 148, 100, 9, 4, 0, 0, 1, '横版'),
  TsigTemplate('t017', '书签 · 诗句', '卡片', '书山有路勤为径', 5, 15, 3, 0, 0, 0, 1, '长条'),
  TsigTemplate('t018', '书签 · 激励', '卡片', '行而不辍\n未来可期', 5, 15, 2.4, 1, 0, 0, 1, '长条'),
  TsigTemplate('t019', '教案 · 备课', '办公', '课题：\n\n教学目标：\n\n教学重难点：\n\n教学过程：', 185, 260, 8, 4, 0, 0, 0, '16K'),
  TsigTemplate('t020', '笔记 · 康奈尔', '办公', '线索\n\n\n笔记\n\n\n总结', 210, 297, 9, 4, 0, 0, 0, 'A4'),
  TsigTemplate('t021', '菜单 · 餐厅', '商业', '今日特选\n\n\n\n\n\n谢谢惠顾', 148, 210, 12, 5, 0, 0, 1, 'A5'),
  TsigTemplate('t022', '座位牌', '商业', '嘉宾\n\n\n姓名', 100, 50, 18, 0, 0, 0, 1, '折叠桌卡'),
  TsigTemplate('t023', '标签 · 姓名', '商业', '姓名：\n部门：', 70, 40, 8, 1, 0, 0, 0, ''),
  TsigTemplate('t024', '月历 · 十二月', '办公', '一月 二月 三月 四月\n五月 六月 七月 八月\n九月 十月 十一月 十二月', 210, 297, 12, 10, 0, 0, 1, 'A4'),
  TsigTemplate('t025', '手账 · 周计划', '办公', '本周重点\n\n\n周一\n周二\n周三\n周四\n周五', 148, 210, 9, 4, 0, 0, 0, 'A5'),
  TsigTemplate('t026', '读书笔记', '办公', '书名：\n作者：\n\n摘抄：\n\n\n感想：', 148, 210, 9, 4, 0, 0, 0, 'A5'),
  TsigTemplate('t027', '茶会 · 席位卡', '商业', '茶\n席', 100, 50, 20, 0, 0, 0, 1, '折叠桌卡'),
  TsigTemplate('t028', '禅意 · 一炷香', '书法', '静', 40, 40, 24, 0, 0, 0, 1, '斗方'),
  TsigTemplate('t029', '节气 · 小雪', '书法', '小雪', 40, 40, 22, 0, 0, 0, 1, '斗方'),
  TsigTemplate('t030', '新年 · 万事顺意', '书法', '万事顺意', 60, 20, 16, 0, 0, 0, 1, '横批'),
  TsigTemplate('t031', '毕业 · 纪念', '卡片', '毕业快乐\n前程似锦', 148, 100, 14, 5, 0, 0, 1, '横版'),
  TsigTemplate('t032', '生日 · 贺卡', '卡片', '生日快乐\n岁岁平安', 148, 100, 14, 5, 0, 0, 1, '横版'),
  TsigTemplate('t033', '感谢 · 卡片', '卡片', '承蒙关照\n不胜感激', 148, 100, 12, 5, 0, 0, 1, '横版'),
  TsigTemplate('t034', '道歉 · 卡片', '卡片', '对不起\n请原谅我', 148, 100, 14, 5, 0, 0, 1, '横版'),
  TsigTemplate('t035', '邀请 · 开业', '请柬', '开业大吉\n敬备薄酌 恭候光临', 180, 120, 10, 4, 0, 0, 1, '横版'),
  TsigTemplate('t036', '证书 · 结业', '奖状', '结业证书\n\n同学：\n完成全部课程，准予结业。', 420, 297, 18, 10, 0, 0, 1, '横版'),
  TsigTemplate('t037', '证书 · 荣誉', '奖状', '荣誉证书\n\n特授予\n荣誉称号。', 420, 297, 18, 10, 0, 0, 1, '横版'),
  TsigTemplate('t038', '信封 · 中式', '信札', '收件人：\n地址：\n电话：', 220, 110, 8, 4, 0, 0, 0, '横式'),
  TsigTemplate('t039', '信封 · 西式', '信札', 'From:\nTo:', 220, 110, 7, 4, 0, 0, 0, '横式'),
  TsigTemplate('t040', '稿纸 · 方格', '练字', '', 190, 265, 8, 0, 20, 20, 0, '方格稿纸'),
  TsigTemplate('t041', '诗笺 · 五言', '书法', '白日依山尽\n黄河入海流\n欲穷千里目\n更上一层楼', 140, 210, 12, 5, 0, 0, 1, '竖版'),
  TsigTemplate('t042', '诗笺 · 七言', '书法', '朝辞白帝彩云间\n千里江陵一日还', 140, 210, 11, 5, 0, 0, 1, '竖版'),
  TsigTemplate('t043', '家书', '信札', '父母大人膝下：\n\n\n\n儿一切安好，勿念。', 140, 210, 9, 6, 0, 0, 0, '竖版'),
  TsigTemplate('t044', '情书', '信札', '见字如晤：\n\n\n\n纸短情长。', 140, 210, 9, 6, 0, 0, 0, '竖版'),
  TsigTemplate('t045', '日程 · 日计划', '办公', '今日三件事\n\n1.\n2.\n3.', 148, 210, 9, 4, 0, 0, 0, 'A5'),
  TsigTemplate('t046', '清单 · 待办', '办公', '□ \n□ \n□ \n□ ', 148, 210, 10, 6, 0, 0, 0, 'A5'),
  TsigTemplate('t047', '节气 · 二十四节气', '书法', '春雨惊春清谷天\n夏满芒夏暑相连\n秋处露秋寒霜降\n冬雪雪冬小大寒', 210, 297, 14, 8, 0, 0, 1, 'A4'),
  TsigTemplate('t048', '国学 · 三字经', '书法', '人之初 性本善\n性相近 习相远', 210, 297, 14, 8, 0, 0, 1, 'A4'),
  TsigTemplate('t049', '禅语 · 心经', '书法', '观自在菩萨\n行深般若波罗蜜多时', 140, 210, 11, 5, 0, 0, 1, '竖版'),
  TsigTemplate('t050', '品牌 · Slogan', '演示', '点石成金\nTransmuting Stone into Gold', 140, 100, 10, 4, 0, 0, 1, '横版'),
  TsigTemplate('t051', '欢迎牌', '商业', '欢迎光临', 100, 50, 20, 0, 0, 0, 1, ''),
  TsigTemplate('t052', '提示牌 · 请勿打扰', '商业', '请勿打扰', 100, 50, 16, 0, 0, 0, 1, ''),
  TsigTemplate('t053', '产品标签', '商业', '品名：\n规格：\n日期：', 70, 40, 6, 2, 0, 0, 0, ''),
];
