#!/usr/bin/env python3
"""Dump the text lines of a PDF with their baselines, for comparing the Typst
output against the LaTeX reference.
Usage: lines.py file.pdf [pages]   (pages e.g. 2 or 1-3)
Output per line: page, baseline y (pt from top), x of first glyph, font, size, text."""
import sys, pymupdf
doc = pymupdf.open(sys.argv[1])
rng = range(len(doc))
if len(sys.argv) > 2:
    a, _, b = sys.argv[2].partition('-'); rng = range(int(a)-1, int(b or a))
for pno in rng:
    rows = {}
    for b in doc[pno].get_text("rawdict")["blocks"]:
        for l in b.get("lines", []):
            for s in l["spans"]:
                for c in s["chars"]:
                    if not c["c"].strip(): continue
                    y = round(c["origin"][1], 1)
                    rows.setdefault(y, []).append((c["origin"][0], c["c"], s["font"], s["size"], c["bbox"][2]))
    for y in sorted(rows):
        cs = sorted(rows[y])
        # split a row into segments at wide gaps (two-column pages)
        segs, cur = [], [cs[0]]
        for prev, c in zip(cs, cs[1:]):
            if c[0] - prev[4] > 12: segs.append(cur); cur = [c]
            else: cur.append(c)
        segs.append(cur)
        for seg in segs:
            txt, last = "", None
            for x, ch, f, sz, x1 in seg:
                if last is not None and x - last > sz * 0.12: txt += " "
                txt += ch; last = x1
            x0, _, f0, s0, _ = seg[0]
            print(f"{pno+1:2d} {y:7.2f} x={x0:6.2f} {f0[:22]:22s} {s0:5.2f} {txt[:72]}")
