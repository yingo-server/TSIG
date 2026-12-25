#!/usr/bin/env python3
"""TSIG 分层门禁：surface → domain → base → kernel（+ platform）。

只做静态 import 检查。用法：python3 tools/layer_audit.py [--fatal]
"""
import os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIB = os.path.join(ROOT, 'app', 'lib')
IMPORT_RE = re.compile(r"import\s+'([^']+)'")

def norm_target(src, imp):
    if imp.startswith('package:tsig/'):
        return 'lib/' + imp[len('package:tsig/'):]
    if imp.startswith('dart:') or imp.startswith('package:'):
        return None
    return os.path.normpath(os.path.join(os.path.dirname(src), imp)).replace('\\', '/')

def layer_of(path):
    if path == 'lib/main.dart': return 'main'
    if not path.startswith('lib/'): return None
    return path[4:].split('/')[0]

def check_file(rel, text, violations):
    for m in IMPORT_RE.finditer(text):
        t = norm_target(rel, m.group(1))
        if not t or not t.startswith('lib/'): continue
        src_layer = layer_of(rel); dst_layer = layer_of(t)
        if (src_layer == dst_layer and src_layer != 'surface') or dst_layer is None or src_layer == 'main': continue
        def bad(msg): violations.append(f'{rel}: {msg} -> {t}')

        if src_layer == 'kernel':
            if dst_layer != 'kernel': bad(f'kernel 只能依赖 kernel（{dst_layer}）')
        elif src_layer == 'platform':
            if dst_layer not in ('kernel', 'platform'): bad(f'platform 只能依赖 kernel/platform（{dst_layer}）')
        elif src_layer == 'base':
            if dst_layer not in ('kernel', 'platform', 'base'): bad(f'base 只能向下依赖 kernel/platform（{dst_layer}）')
        elif src_layer == 'domain':
            if dst_layer not in ('kernel', 'platform', 'domain'):
                if not (rel == 'lib/domain/domain_bridge.dart' and dst_layer == 'base'):
                    bad(f'domain 不得依赖 {dst_layer}（仅 domain_bridge.dart 可接 base 装配根）')
        elif src_layer == 'surface':
            if rel in ('lib/surface/surface_bridge.dart',):
                continue  # 展示层装配根
            if rel in ('lib/surface/types.dart', 'lib/surface/core/dto.dart'):
                if dst_layer not in ('domain', 'surface', 'kernel'): bad(f'类型门面不得依赖 {dst_layer}')
                continue
            if dst_layer in ('kernel', 'base'):
                bad(f'surface 不得直接依赖 {dst_layer}')
            if dst_layer == 'domain':
                if '/controller/' in rel and t == 'lib/domain/domain_bridge.dart':
                    continue
                if '/view/' in rel and t == 'lib/surface/core/dto.dart':
                    continue
                bad('surface 只允许经 types.dart / domain_bridge.dart 接触领域层')
            if dst_layer == 'surface':
                if rel.startswith('lib/surface/view/'):
                    if t.startswith('lib/surface/controller/') or t.startswith('lib/surface/pages/') or t == 'lib/surface/surface_bridge.dart' or t == 'lib/surface/types.dart':
                        bad(f'view 只能依赖 view/core（禁止 {t}）')
                if rel.startswith('lib/surface/controller/'):
                    if t.startswith('lib/surface/pages/'):
                        bad('controller 不得依赖 pages')
                if rel.startswith('lib/surface/pages/'):
                    if t.startswith('lib/surface/controller/') and not t.endswith('controller/workspace_controller.dart') and not t.endswith('controller/settings_controller.dart') and not t.endswith('controller/projects_controller.dart') and not t.endswith('controller/async_controller.dart') and not t.endswith('controller/feedback.dart'):
                        bad(f'pages 只能依赖公开控制器（{t}）')

def main():
    violations = []
    count = 0
    for root, _, files in os.walk(LIB):
        for f in files:
            if not f.endswith('.dart'): continue
            full = os.path.join(root, f)
            rel = os.path.relpath(full, os.path.join(ROOT, 'app')).replace('\\', '/')
            text = open(full, encoding='utf-8').read()
            count += 1
            check_file(rel, text, violations)
    if violations:
        print(f'layer_audit: {len(violations)} 项违规（扫描 {count} 文件）')
        for v in violations: print('  -', v)
    else:
        print(f'layer_audit: OK（{count} 文件，0 违规）')
    if violations and '--fatal' in sys.argv:
        sys.exit(1)

if __name__ == '__main__':
    main()
