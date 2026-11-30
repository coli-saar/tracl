#!/bin/sh
# Builds the LaTeX references and Typst versions of the class-option tests
# and compares them. Needs pdflatex (with lipsum), typst and python3+pymupdf.
set -e
here=$(cd "$(dirname "$0")" && pwd)
root="$here/../.."
build=${BUILD:-/tmp/coli-options}
mkdir -p "$build"
python3 "$here/make.py"
cp "$here"/*.tex "$root/reference/latex/clv2025.cls" "$build/"
for opt in discussion bookreview brief pubrec index; do
  (cd "$build" && pdflatex -interaction=nonstopmode "$opt.tex" >/dev/null && pdflatex -interaction=nonstopmode "$opt.tex" >/dev/null)
  cp "$build/$opt.pdf" "$here/$opt-latex.pdf"
  typst compile --root "$root" "$here/$opt.typ" "$here/$opt-typst.pdf"
  python3 "$root/tests/layout/comparepdf.py" "$here/$opt-latex.pdf" "$here/$opt-typst.pdf" "$here/$opt-comparison.pdf"
  printf '%-11s ' "$opt:"; python3 "$root/tests/layout/summary.py" "$here/$opt-latex.pdf" "$here/$opt-typst.pdf"
done
