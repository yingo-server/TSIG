/// 在线字库 — 与奎享雕刻同一套后端（登录、列表、下载、导入）。
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../types.dart';
import '../../controller/feedback.dart';
import '../../controller/workspace_controller.dart';
import '../../view/foundation/tsig_surface.dart';
import '../../view/inputs/tsig_inputs.dart';
import '../../view/layout/tsig_layout.dart';
import '../../view/tokens/tsig_tones.dart';

class OnlineFontPage extends StatefulWidget {
  const OnlineFontPage({super.key});

  @override
  State<OnlineFontPage> createState() => _OnlineFontPageState();
}

class _OnlineFontPageState extends State<OnlineFontPage> {
  final KvenjoyApi _api = KvenjoyApi();
  final TextEditingController _user = TextEditingController();
  final TextEditingController _pass = TextEditingController();
  final TextEditingController _search = TextEditingController();
  final TextEditingController _code = TextEditingController();
  final List<KvenjoyFont> _fonts = [];
  bool _busy = false;
  bool _loggedIn = false;
  int _order = 0;
  int _page = 0;
  int _totalPage = 1;
  String? _error;

  @override
  void dispose() {
    _api.close();
    _user.dispose();
    _pass.dispose();
    _search.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _api.login(_user.text, _pass.text, code: _code.text);
      if (!mounted) return;
      setState(() {
        _loggedIn = true;
      });
      await _reload();
    } on KvenjoyException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '网络错误');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reload() async {
    if (!_loggedIn) return;
    setState(() {
      _busy = true;
      _error = null;
      _page = 0;
    });
    try {
      final res = await _api.listFonts(order: _order, page: 0, filter: _search.text);
      if (!mounted) return;
      setState(() {
        _fonts
          ..clear()
          ..addAll(res.list);
        _totalPage = res.totalPage;
        _page = 0;
      });
    } on KvenjoyException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = '网络错误');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _loadMore() async {
    if (_busy || _page + 1 >= _totalPage) return;
    setState(() => _busy = true);
    try {
      final res = await _api.listFonts(order: _order, page: _page + 1, filter: _search.text);
      if (!mounted) return;
      setState(() {
        _fonts.addAll(res.list);
        _page++;
        _totalPage = res.totalPage;
      });
    } on KvenjoyException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = '网络错误');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _download(KvenjoyFont font) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final state = context.read<WorkspaceController>();
    try {
      final bytes = await _api.downloadFont(font);
      final safe = '${font.name}_${font.author}'.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
      final name = '$safe.gfont';
      final ok = await state.importFont(name, bytes);
      if (!mounted) return;
      if (ok) {
        showTsigSuccess(context, '已下载：${font.name}');
      } else {
        showTsigError(context, state.lastError ?? '导入失败');
      }
    } on KvenjoyException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = '下载失败');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return TsigPageScaffold(
      title: '在线字库',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!_loggedIn) _loginPanel(theme, scheme),
              if (_loggedIn) ...[
                Row(
                  children: [
                    Expanded(
                      child: TsigTextField(
                        controller: _search,
                        label: '搜索',
                        hint: '',
                        onSubmitted: (_) => _reload(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _busy ? null : _reload,
                      child: const Text('搜索'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final o in const [(0, '热门'), (1, '点赞'), (2, '最新')])
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(o.$2),
                          selected: _order == o.$1,
                          onSelected: (_) {
                            setState(() => _order = o.$1);
                            _reload();
                          },
                        ),
                      ),
                    const Spacer(),
                    Text('${_fonts.length} 个', style: theme.textTheme.labelSmall),
                  ],
                ),
              ],
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TsigBanner(tone: TsigTone.danger, title: '错误', message: _error!),
                ),
              const SizedBox(height: 8),
              if (_busy) const LinearProgressIndicator(),
              if (_loggedIn && !_busy && _fonts.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text('暂无字库')),
                ),
              for (final f in _fonts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TsigCard(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.font_download_outlined, size: 20, color: scheme.onSecondaryContainer),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                f.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmallEmphasized,
                              ),
                              Text(
                                '${f.author} · ${f.glyphCount} 字',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: _busy ? null : () => _download(f),
                          child: const Text('下载'),
                        ),
                      ],
                    ),
                  ),
                ),
              if (_loggedIn && _page + 1 < _totalPage)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: OutlinedButton(
                    onPressed: _busy ? null : _loadMore,
                    child: const Text('更多'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _loginPanel(ThemeData theme, ColorScheme scheme) {
    return TsigSectionCard(
      title: '奎享登录',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigTextField(
            controller: _user,
            label: '账号',
            hint: '',
            keyboardType: TextInputType.text,
          ),
          const SizedBox(height: 8),
          TsigTextField(
            controller: _pass,
            label: '密码',
            hint: '',
            obscureText: true,
          ),
          const SizedBox(height: 8),
          TsigTextField(
            controller: _code,
            label: '验证码',
            hint: '',
            keyboardType: TextInputType.text,
          ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: _busy ? null : _login,
            child: Text(_busy ? '登录中' : '登录'),
          ),
        ],
      ),
    );
  }
}
