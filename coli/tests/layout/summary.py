#!/usr/bin/env python3
"""Summarize compare.py output: matched lines, how many within 0.5pt / 2pt
of the reference, how many start more than 0.5pt left or right of it, lines
not found, and pages per document.
Usage: summary.py ref.pdf typst.pdf"""
import subprocess, sys, re, pymupdf
out = subprocess.run([sys.executable, __file__.replace("summary.py", "compare.py"), *sys.argv[1:3]],
                     capture_output=True, text=True).stdout.splitlines()
dys, dxs, missing = [], [], 0
for l in out:
    if "[not found]" in l: missing += 1; continue
    m = re.search(r"\| p(\d+) .*?dy=\s*([+-][\d.]+)", l)
    r = re.match(r"p(\d+)", l)
    if m and r:
        dys.append(float(m.group(2)) if m.group(1) == r.group(1) else 999)
        xs = re.findall(r"x=\s*([\d.]+)", l)
        dxs.append(abs(float(xs[1]) - float(xs[0])))
n = len(dys)
pages = [len(pymupdf.open(f)) for f in sys.argv[1:3]]
print(f"pages {pages[0]}/{pages[1]}  lines {n + missing}: matched {n}, "
      f"|dy|<=0.5pt {sum(abs(d) <= 0.5 for d in dys)}, <=2pt {sum(abs(d) <= 2 for d in dys)}, "
      f"other page {sum(d == 999 for d in dys)}, |dx|>0.5pt {sum(d > 0.5 for d in dxs)}, not found {missing}")
