/// Keyboard shortcut catalog for desktop platforms.
library;

class TsigShortcut {
  final String keys;
  final String action;
  final String scope;
  const TsigShortcut(this.keys, this.action, this.scope);
}

const List<String> kTsigShortcutScopes = ['全部', '全局', '导航', '创作台', '字库', '机器', '工具箱', '无障碍'];
const List<TsigShortcut> kTsigShortcuts = [
  TsigShortcut('Ctrl / Cmd + N', '新建工程', '全局'),
  TsigShortcut('Ctrl / Cmd + O', '打开字库', '字库'),
  TsigShortcut('Ctrl / Cmd + S', '保存当前设置', '全局'),
  TsigShortcut('Ctrl / Cmd + P', '快速前往', '全局'),
  TsigShortcut('Ctrl / Cmd + K', '搜索命令', '全局'),
  TsigShortcut('Ctrl / Cmd + ,', '打开设置', '全局'),
  TsigShortcut('Ctrl / Cmd + 1..5', '切换主模块', '导航'),
  TsigShortcut('Ctrl / Cmd + Enter', '开始书写', '创作台'),
  TsigShortcut('Ctrl / Cmd + Shift + P', '暂停 / 继续作业', '机器'),
  TsigShortcut('Ctrl / Cmd + .', '停止作业', '机器'),
  TsigShortcut('Ctrl / Cmd + R', '回原点', '机器'),
  TsigShortcut('Ctrl / Cmd + Shift + R', '刷新状态', '机器'),
  TsigShortcut('Ctrl / Cmd + +', '增大字号', '创作台'),
  TsigShortcut('Ctrl / Cmd + -', '减小字号', '创作台'),
  TsigShortcut('Ctrl / Cmd + 0', '重置缩放', '创作台'),
  TsigShortcut('方向键', '点动机器（步长 = 当前设置）', '机器'),
  TsigShortcut('Shift + 方向键', '大步长点动', '机器'),
  TsigShortcut('Alt + 方向键', '微调点动', '机器'),
  TsigShortcut('Space', '抬笔 / 落笔测试', '机器'),
  TsigShortcut('Ctrl / Cmd + G', '切换田字格', '创作台'),
  TsigShortcut('Ctrl / Cmd + L', '切换分栏', '创作台'),
  TsigShortcut('Ctrl / Cmd + J', '切换手写抖动', '创作台'),
  TsigShortcut('Ctrl / Cmd + B', '切换笔画顺序优化', '创作台'),
  TsigShortcut('Ctrl / Cmd + F', '字体体检', '字库'),
  TsigShortcut('Ctrl / Cmd + M', '打开固件兼容矩阵', '工具箱'),
  TsigShortcut('Ctrl / Cmd + U', '单位换算', '工具箱'),
  TsigShortcut('Ctrl / Cmd + T', '模板与文案', '工具箱'),
  TsigShortcut('Ctrl / Cmd + H', '快捷键帮助', '全局'),
  TsigShortcut('Esc', '关闭弹层 / 取消操作', '全局'),
  TsigShortcut('Tab', '聚焦下一个控件', '无障碍'),
  TsigShortcut('Shift + Tab', '聚焦上一个控件', '无障碍'),
  TsigShortcut('Enter', '确认 / 提交', '全局'),
  TsigShortcut('Backspace', '删除选中项', '列表'),
  TsigShortcut('F1', '帮助', '全局'),
  TsigShortcut('F2', '重命名', '列表'),
  TsigShortcut('F5', '刷新', '全局'),
  TsigShortcut('F11 / Fn + F', '全屏创作台', '创作台'),
];
