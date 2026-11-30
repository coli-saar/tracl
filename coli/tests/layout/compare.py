#!/usr/bin/env python3
"""Compare baselines of two PDFs line by line (matched by the first words).
Usage: compare.py reference.pdf typst.pdf"""
import sys, subprocess, re
def load(f):
    out = subprocess.run([sys.executable, __file__.replace('compare.py', 'lines.py'), f], capture_output=True, text=True).stdout
    rows = []
    for line in out.splitlines():
        m = re.match(r'\s*(\d+)\s+([\d.]+) x=\s*([\d.]+) (\S+)\s+([\d.]+) (.*)', line)
        if m: rows.append((int(m[1]), float(m[2]), float(m[3]), m[4], float(m[5]), m[6]))
    return rows
def key(t): return re.sub(r'\W', '', t)[:14]
ref, ty = load(sys.argv[1]), load(sys.argv[2])
tyk = {}
for r in ty: tyk.setdefault(key(r[5]), []).append(r)
for r in ref:
    k = key(r[5])
    if len(k) < 6: continue
    c = tyk.get(k)
    if not c: print(f"REF p{r[0]} {r[1]:7.2f} {'':>24} {r[5][:50]}   [not found]"); continue
    t = c.pop(0)
    flag = "" if t[0] == r[0] and abs(t[1]-r[1]) < 0.6 and abs(t[2]-r[2]) < 0.6 else "  <--"
    print(f"p{r[0]} y={r[1]:7.2f} x={r[2]:6.2f} | p{t[0]} y={t[1]:7.2f} x={t[2]:6.2f} dy={t[1]-r[1]:+6.2f}{flag}  {r[5][:40]}")
