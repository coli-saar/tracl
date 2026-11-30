#!/usr/bin/env python3
"""Render two PDFs page by page side by side (left: reference, right: Typst).
Usage: sidebyside.py ref.pdf typst.pdf out-prefix [dpi] [pages, e.g. 1-3]"""
import sys, pymupdf
from PIL import Image, ImageDraw
ref, ty, out = sys.argv[1:4]
dpi = int(sys.argv[4]) if len(sys.argv) > 4 else 70
a, b = pymupdf.open(ref), pymupdf.open(ty)
n = max(len(a), len(b))
pages = range(n)
if len(sys.argv) > 5:
    x, _, y = sys.argv[5].partition('-'); pages = range(int(x)-1, int(y or x))
def img(doc, i):
    if i >= len(doc): return None
    pix = doc[i].get_pixmap(dpi=dpi)
    return Image.frombytes('RGB', (pix.width, pix.height), pix.samples)
for i in pages:
    l, r = img(a, i), img(b, i)
    w = (l or r).width; h = (l or r).height
    o = Image.new('RGB', (2 * w + 10, h), 'gray')
    if l: o.paste(l, (0, 0))
    if r: o.paste(r, (w + 10, 0))
    o.save(f"{out}-{i+1}.png")
