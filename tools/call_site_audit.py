#!/usr/bin/env python3
"""调用点核销审计：判断 1888 个已核销策略 Swift 文件是否被真实 App 文件（非策略文件）直接/传递引用。

用法: python tools/call_site_audit.py --repo-root . [--out-dir docs]
输出: docs/call_site_status.csv 与 docs/CALL_SITE_REPORT.md
"""
import argparse, csv, os, re, collections

DECL_RE = re.compile(r'^(?:@\w+(?:\([^)]*\))?\s*)*(?:public\s+|internal\s+|open\s+|final\s+)*(struct|enum|class|protocol|typealias|func|let|var)\s+([A-Za-z_][A-Za-z0-9_]*)', re.M)
IDENT_RE = re.compile(r'[A-Za-z_][A-Za-z0-9_]*')

def collect_swift(repo_root):
    base = os.path.join(repo_root, 'BiliPai')
    out = []
    for root, _dirs, files in os.walk(base):
        for name in files:
            if name.endswith('.swift'):
                p = os.path.join(root, name)
                out.append(os.path.relpath(p, base).replace(os.sep, '/'))
    return sorted(out)

def read(repo_root, rel):
    return open(os.path.join(repo_root, 'BiliPai', rel), encoding='utf-8').read()

def extract_public_symbols(text):
    syms = set()
    depth = 0
    for line in text.splitlines():
        s = line.lstrip()
        if depth == 0 and not s.startswith('//') and not s.startswith('/*') and not s.startswith('*'):
            if not (s.startswith('private ') or s.startswith('fileprivate ')):
                m = DECL_RE.match(s)
                if m:
                    sym = m.group(2)
                    if sym not in ('init', 'deinit', 'subscript'):
                        syms.add(sym)
        depth += line.count('{') - line.count('}')
        if depth < 0:
            depth = 0
    # 同时收集嵌套/静态函数名（如 enum XxxPolicy { static func ... }）
    for line in text.splitlines():
        s = line.strip()
        if s.startswith('//') or s.startswith('/*') or s.startswith('*'):
            continue
        if s.startswith('private ') or s.startswith('fileprivate '):
            continue
        m = re.match(r'^(?:@\w+(?:\([^)]*\))?\s*)*(?:public\s+|internal\s+|open\s+|static\s+|class\s+|override\s+|final\s+)*func\s+([A-Za-z_][A-Za-z0-9_]*)', s)
        if m:
            syms.add(m.group(1))
    return syms

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--repo-root', default='.')
    ap.add_argument('--out-dir', default=None)
    args = ap.parse_args()
    repo_root = os.path.abspath(args.repo_root)
    out_dir = os.path.abspath(args.out_dir or os.path.join(repo_root, 'docs'))
    os.makedirs(out_dir, exist_ok=True)
    rows = list(csv.DictReader(open(os.path.join(out_dir, 'upstream_file_gap.csv'), encoding='utf-8-sig')))
    verified = [r for r in rows if r.get('status') == 'ported_verified']
    verified_files = {r['swift_counterpart'] for r in verified}
    all_files = collect_swift(repo_root)
    texts = {f: read(repo_root, f) for f in all_files}
    symbols = {f: extract_public_symbols(texts[f]) for f in all_files}
    tokens = {f: set(IDENT_RE.findall(texts[f])) for f in all_files}
    decl_by_symbol = collections.defaultdict(set)
    for f, syms in symbols.items():
        for sym in syms:
            decl_by_symbol[sym].add(f)
    # file -> declared files it references
    refs = {}
    for f in all_files:
        toks = tokens[f]
        targets = set()
        for sym in toks:
            ds = decl_by_symbol.get(sym)
            if ds:
                targets.update(d for d in ds if d != f)
        refs[f] = targets
    app_files = [f for f in all_files if f not in verified_files]
    reachable = set(app_files)
    changed = True
    while changed:
        changed = False
        for f in list(reachable):
            for d in refs.get(f, ()):
                if d not in reachable:
                    reachable.add(d); changed = True
    REGISTRY_FILE = 'App/PolicyIntegrationRegistry.swift'
    business_app = [f for f in app_files if f != REGISTRY_FILE]
    business_reachable = set(business_app)
    changed = True
    while changed:
        changed = False
        for f in list(business_reachable):
            for d in refs.get(f, ()):
                if d == REGISTRY_FILE:
                    continue
                if d not in business_reachable:
                    business_reachable.add(d); changed = True
    # 函数调用检测：某个策略文件声明的函数是否在业务 App 文件中以 name(...) 形式被调用
    func_symbols = {}
    for f in all_files:
        fs = set()
        for line in texts[f].splitlines():
            s = line.strip()
            if s.startswith('//') or s.startswith('private ') or s.startswith('fileprivate '):
                continue
            m = re.match(r'^(?:@\w+(?:\([^)]*\))?\s*)*(?:public\s+|internal\s+|open\s+|static\s+|class\s+|override\s+|final\s+)*func\s+([A-Za-z_][A-Za-z0-9_]*)', s)
            if m: fs.add(m.group(1))
        func_symbols[f] = fs
    called_identifiers = set()
    for f in business_app:
        called_identifiers.update(re.findall(r'([A-Za-z_][A-Za-z0-9_]*)\s*\(', texts[f]))
    called_funcs = set()
    for f, fs in func_symbols.items():
        called_funcs.update(fn for fn in fs if fn in called_identifiers)
    app_direct = collections.defaultdict(set)
    for f in business_app:
        for d in refs.get(f, ()):
            if d in verified_files:
                app_direct[d].add(f)
    out_rows = []
    wired = []
    business_wired = []
    called_files = []
    for r in verified:
        f = r['swift_counterpart']
        is_wired = f in reachable
        is_business = f in business_reachable
        direct_app = sorted(app_direct.get(f, ()))
        called = sorted(fn for fn in func_symbols.get(f, ()) if fn in called_funcs)
        out_rows.append({
            'upstream_file': r['upstream_file'],
            'swift_counterpart': f,
            'declared_symbol_count': len(symbols.get(f, ())),
            'call_site_verified': 'yes' if is_wired else 'no',
            'business_wired': 'yes' if is_business else 'no',
            'called_function_count': len(called),
            'called_functions': ';'.join(called),
            'direct_app_file_count': len(direct_app),
            'direct_app_files': ';'.join(direct_app),
        })
        if is_wired:
            wired.append((r['upstream_file'], f, len(direct_app)))
        if is_business:
            business_wired.append(f)
        if called:
            called_files.append((f, called))
    csv_path = os.path.join(out_dir, 'call_site_status.csv')
    with open(csv_path, 'w', encoding='utf-8-sig', newline='') as fh:
        w = csv.DictWriter(fh, fieldnames=list(out_rows[0].keys()))
        w.writeheader(); w.writerows(out_rows)
    total = len(verified)
    wired_n = len(wired)
    md = []
    md.append('# 调用点核销报告（静态可达性）')
    md.append('')
    md.append('> 在文件级 `ported_verified` 基础上，进一步检查策略文件是否被真实 App 文件（205 个非策略文件）直接或经策略链传递引用。仅表示静态可达，不等于运行时已验证。')
    md.append('')
    md.append(f'- 已核销策略文件总数：**{total}**')
    md.append(f'- 调用点已接通（可达自 App 文件，含注册表）：**{wired_n}**')
    md.append(f'- 仍为仅策略文件：**{total - wired_n}**')
    md.append(f'- 业务级接线（排除 `App/PolicyIntegrationRegistry.swift` 后可达自 App 文件）：**{len(business_wired)}**')
    md.append(f'- 业务 App 中直接调用策略函数的文件：**{len(called_files)}** 个策略文件有函数被 `name(...)` 调用')
    md.append(f'- 真实 App 文件数：**{len(app_files)}**')
    md.append('')
    md.append('## 已接通调用点的策略文件')
    md.append('')
    md.append('| 上游文件 | Swift 对照 | 直接引用的 App 文件数 |')
    md.append('| --- | --- | --- |')
    for up, f, n in sorted(wired):
        md.append(f'| `{up}` | `{f}` | {n} |')
    md.append('')
    with open(os.path.join(out_dir, 'CALL_SITE_REPORT.md'), 'w', encoding='utf-8') as fh:
        fh.write('\n'.join(md) + '\n')
    print(f'total_verified={total} call_site_wired={wired_n} policy_only={total - wired_n} business_wired={len(business_wired)} called_files={len(called_files)} app_files={len(app_files)}')
    print('wired files:')
    for up, f, n in sorted(wired):
        print('  ', f, '<=', n, 'app files')

if __name__ == '__main__':
    main()