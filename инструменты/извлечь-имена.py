#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Извлекает публичные имена прелюдии РуСвифт из файлов библиотеки."""
import re, os, json, sys

CORNER = "/Users/iiiivaska/Разработка/RuSwift/библиотека"
# Список файлов собирается сам: Основа первой (в ней псевдонимы), дальше по алфавиту.
import glob as _glob
_все = sorted(os.path.basename(п) for п in _glob.glob(os.path.join(CORNER, "*.swift")))
FILES = (["Основа.swift"] if "Основа.swift" in _все else []) + [и for и in _все if и != "Основа.swift"]

DECL = re.compile(
    r'^(?P<mods>(?:(?:public|internal|private|fileprivate|open|static|class|final|mutating|nonmutating|override|convenience|required|lazy|weak|unowned|indirect|dynamic|async|nonisolated|consuming|borrowing)\s+)*)'
    r'(?P<kind>typealias|func|var|let|struct|enum|protocol|actor|class|case|init|subscript|associatedtype)\b'
    r'(?P<rest>.*)$')

CONTAINER = re.compile(
    r'^(?P<mods>(?:(?:public|internal|private|fileprivate|open|final|indirect)\s+)*)'
    r'(?P<kind>extension|struct|enum|protocol|actor|class)\s+(?P<name>[^\s:<{]+)(?P<rest>.*)$')

def strip_strings_and_comments(line):
    out = []
    i = 0
    in_str = False
    while i < len(line):
        c = line[i]
        if in_str:
            if c == '\\':
                i += 2; continue
            if c == '"':
                in_str = False
            i += 1; continue
        if c == '"':
            in_str = True; i += 1; continue
        if c == '/' and i+1 < len(line) and line[i+1] == '/':
            break
        out.append(c); i += 1
    return ''.join(out)

def parse(path, fname):
    text = open(path, encoding='utf-8').read()
    lines = text.split('\n')
    entries = []
    stack = []          # список (kind, name, depth_at_open, is_public)
    depth = 0
    doc = []
    for idx, raw in enumerate(lines, 1):
        s = raw.strip()
        if s.startswith('///'):
            doc.append(s[3:].strip())
            continue
        if s.startswith('//') or s.startswith('@'):
            if not s.startswith('//'):
                pass       # атрибут — сохраняем doc
            continue
        if not s:
            doc = []
            continue

        code = strip_strings_and_comments(raw)
        opened_here = None

        m = CONTAINER.match(s)
        if m and '=' not in s.split('{')[0].split(':')[0][:0] + '':
            kind = m.group('kind')
            name = m.group('name')
            mods = m.group('mods')
            is_pub = 'public' in mods or 'open' in mods
            # extension наследует публичность из модификатора
            opened_here = (kind, name, depth, is_pub)
            if kind != 'extension':
                if depth == len(stack):
                    entries.append(dict(file=fname, line=idx, kind=kind, name=name,
                                    context=ctx_of(stack), doc=' '.join(doc),
                                    signature=s.split('{')[0].strip(),
                                    public=is_pub and all(x[3] for x in stack)))
        else:
            m2 = DECL.match(s)
            if m2:
                mods = m2.group('mods')
                kind = m2.group('kind')
                rest = m2.group('rest')
                name = extract_name(kind, rest)
                explicit_pub = 'public' in mods or 'open' in mods
                # член публичного extension/типа публичен по умолчанию,
                # только если сам extension помечен public
                inherited = bool(stack) and stack[-1][3]
                is_pub = explicit_pub or inherited
                if not stack:
                    is_pub = explicit_pub
                if name and is_pub and depth == len(stack) and 'private' not in mods and 'fileprivate' not in mods and 'internal' not in mods:
                    entries.append(dict(file=fname, line=idx, kind=kind, name=name,
                                        context=ctx_of(stack), doc=' '.join(doc),
                                        signature=s.split('{')[0].strip().rstrip(),
                                        public=True))
        doc = []
        opens = code.count('{')
        closes = code.count('}')
        if opened_here and opens > 0:
            stack.append(opened_here)
            depth += 1
            opens -= 1
        depth += opens
        for _ in range(closes):
            if stack and stack[-1][2] == depth - 1:
                stack.pop()
            depth -= 1
    return entries

def ctx_of(stack):
    if not stack:
        return ""
    return " › ".join(x[1] for x in stack)

def extract_name(kind, rest):
    rest = rest.strip()
    if kind == 'init':
        return 'init'
    if kind == 'subscript':
        return 'subscript'
    m = re.match(r'^([^\s(<:={,]+)', rest)
    if not m:
        return None
    return m.group(1)

all_entries = []
for f in FILES:
    p = os.path.join(CORNER, f)
    all_entries.extend(parse(p, f))

json.dump(all_entries, open(sys.argv[1], 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(len(all_entries), "записей")
from collections import Counter
c = Counter(e['file'] for e in all_entries)
for f in FILES:
    print(f"  {f}: {c[f]}")
