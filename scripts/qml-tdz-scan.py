#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Störm
#
# qml-tdz-scan.py: list QML/JavaScript functions that Qt 6.12.1 refuses to load
# with "Type annotations on default parameters are not supported."
#
# The pattern: a type-annotated parameter whose name is read inside a default
# value of the same parameter list, e.g.
#     function f(value: int, easing = (value != 0) ? 1 : 2): void { ... }
# Qt 6.12.1 (qtdeclarative commit fe1c92c5, "V4: Properly TDZ check
# self-referencing default parameters", QTBUG-108362) sends such a parameter
# through the default-parameter set-up step, which has always refused type
# annotations (src/qml/compiler/qv4codegen.cpp,
# initializeAndDestructureBindingElement). Qt 6.12.0 did not.
#
# Read-only: it only reads files under the folders given. Text matching, not a
# full parser, so treat a hit as "look at this line".
#
# Usage: python3 -I qml-tdz-scan.py FOLDER [FOLDER ...]
#
# Sources (read 30 November 2026): qtdeclarative v6.12.0 and v6.12.1,
# https://github.com/qt/qtdeclarative ; Plasma Mobile 6.8.3,
# kwin/mobiletaskswitcher/package/contents/ui/TaskList.qml line 129,
# https://github.com/KDE/plasma-mobile
# Authors: Störm, with Claude Opus 5.5 assisting, 30 November 2026.
import os
import re
import sys

FUNC_RE = re.compile(r'function\s+([A-Za-z_]\w*)\s*\(')


def params_of(src, start):
    depth, i = 1, start
    while i < len(src) and depth:
        c = src[i]
        if c == '(':
            depth += 1
        elif c == ')':
            depth -= 1
        i += 1
    return src[start:i - 1]


def split_top(s):
    out, depth, cur = [], 0, ''
    for c in s:
        if c in '([{':
            depth += 1
        elif c in ')]}':
            depth -= 1
        if c == ',' and depth == 0:
            out.append(cur)
            cur = ''
        else:
            cur += c
    if cur.strip():
        out.append(cur)
    return out


def main(roots):
    hits = 0
    for root in roots:
        for dp, _dn, fn in os.walk(root):
            for f in fn:
                if not f.endswith(('.qml', '.js', '.mjs')):
                    continue
                p = os.path.join(dp, f)
                try:
                    with open(p, encoding='utf-8', errors='replace') as fh:
                        src = fh.read()
                except OSError:
                    continue
                for m in FUNC_RE.finditer(src):
                    annotated, defaults = [], []
                    for q in split_top(params_of(src, m.end())):
                        name_part, _, init = q.partition('=')
                        name = name_part.split(':')[0].strip()
                        if ':' in name_part:
                            annotated.append(name)
                        if init:
                            defaults.append(init)
                    bad = [a for a in annotated
                           if any(re.search(r'\b%s\b' % re.escape(a), d) for d in defaults)]
                    if bad:
                        hits += 1
                        line = src.count('\n', 0, m.start()) + 1
                        print(f"{p}:{line}: {m.group(1)} ({', '.join(bad)})")
    print(f"{hits} affected function(s)", file=sys.stderr)


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit('usage: qml-tdz-scan.py FOLDER [FOLDER ...]')
    main(sys.argv[1:])
