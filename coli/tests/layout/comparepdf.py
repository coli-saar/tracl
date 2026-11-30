#!/usr/bin/env python3
"""Put the pages of two PDFs side by side into one PDF (left: LaTeX
reference, right: Typst), as vector graphics.
Usage: comparepdf.py ref.pdf typst.pdf out.pdf"""
import sys, pymupdf
ref, ty, out = (pymupdf.open(f) for f in sys.argv[1:3]), None, sys.argv[3]
a, b = pymupdf.open(sys.argv[1]), pymupdf.open(sys.argv[2])
w, h = a[0].rect.width, a[0].rect.height
gap = 18
o = pymupdf.open()
for i in range(max(len(a), len(b))):
    p = o.new_page(width=2 * w + gap, height=h + 14)
    p.draw_rect(pymupdf.Rect(w, 0, w + gap, h + 14), color=None, fill=(0.6, 0.6, 0.6))
    if i < len(a): p.show_pdf_page(pymupdf.Rect(0, 14, w, h + 14), a, i)
    if i < len(b): p.show_pdf_page(pymupdf.Rect(w + gap, 14, 2 * w + gap, h + 14), b, i)
    p.insert_text((6, 10), f"LaTeX (clv2025.cls), page {i+1}", fontsize=7)
    p.insert_text((w + gap + 6, 10), f"Typst, page {i+1}", fontsize=7)
o.save(out, garbage=3, deflate=True)
