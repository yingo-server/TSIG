#!/usr/bin/env python3
"""TSIG 展示层子层门禁（view / controller / core / pages）。
用法：python3 tools/surface_audit.py [--fatal]
"""
import os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIB = os.path.join(ROOT, 'app', 'lib', 'surface')
IMPORT_RE = re.compile(r"import\s+'([^']+)'")

FORBIDDEN_IN_VIEW = (
    'SurfaceBridge', 'showDialog', 'showModalBottomSheet', 'ScaffoldMessenger',
    'SharedPreferences', 'Navigator.of', 'domain/', 'base/', 'controller/', 'pages/',
)
CONTROLLER_FORBIDDEN_IMPORT = ('/pages/', 'surface_bridge.dart')

def resolve(src, imp):
    if imp.startswith('package:tsig/'):
        return os.path.join(LIB, '..', imp[len('package:tsig/'):])
    if imp.startswith(('dart:', 'package:')):
        return None
    return os.path.normpath(os.path.join(os.path.dirname(src), imp))

def main():
    v = []
    n = 0
    for root, _, files in os.walk(LIB):
        for f in files:
            if not f.endswith('.dart'): continue
            full = os.path.join(root, f)
            rel = os.path.relpath(full, LIB).replace('\\', '/')
            text = open(full, encoding='utf-8').read()
            n += 1
            imports = [resolve(full, m.group(1)) or m.group(1) for m in IMPORT_RE.finditer(text)]
            if rel.startswith('view/'):
                for name in FORBIDDEN_IN_VIEW:
                    if name in text:
                        v.append(f'surface/{rel}: view 禁止出现 "{name}"')
                for imp in IMPORT_RE.finditer(text):
                    t = imp.group(1)
                    if any(x in t for x in ('/controller/', '/pages/', 'surface_bridge.dart', 'surface/types.dart')):
                        v.append(f'surface/{rel}: view 禁止 import {t}')
            if rel.startswith('controller/'):
                for t in imports:
                    if any(x in str(t) for x in CONTROLLER_FORBIDDEN_IMPORT):
                        v.append(f'surface/{rel}: controller 禁止 import {t}')
            if rel.startswith('pages/'):
                for imp in IMPORT_RE.finditer(text):
                    t = resolve(full, imp.group(1)) or imp.group(1)
                    ts = str(t).replace('\\', '/')
                    if '/lib/domain/' in ts or '/lib/base/' in ts or '/lib/kernel/' in ts:
                        v.append(f'surface/{rel}: pages 禁止直接 import 逻辑层实现 {imp.group(1)}')
    if v:
        print(f'surface_audit: {len(v)} 项违规（扫描 {n} 文件）')
        for x in v: print('  -', x)
    else:
        print(f'surface_audit: OK（{n} 文件，0 违规）')
    if v and '--fatal' in sys.argv: sys.exit(1)

if __name__ == '__main__': main()
