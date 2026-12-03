# tracoli: Typst template for *Computational Linguistics*

tracoli is a Typst template that reproduces the layout of the journal *Computational
Linguistics* (MIT Press / ACL), modeled on the official LaTeX class
`clv2025.cls` and the BibTeX style `compling.bst` from the
[CL style page](https://cljournal.org/index.php/cljournal/StyleGuide).
The bibliography is typeset with [Pergamon](https://typst.app/universe/package/pergamon) 0.8.0.

It lives next to tracl, but is a separate template: CL is a single-column
6.75 × 10 in journal page set in Palatino, and shares almost nothing with the
two-column *ACL layout except the citation conventions.

All class options of `clv2025.cls` are available (see
[Article types](#article-types-class-options)), and pages are filled to the
bottom like LaTeX's `\flushbottom` (see [Flush bottom](#flush-bottom)).

## Usage

Start a new article from the template with

```
typst init @preview/tracoli
```

or import the package into an existing document:

```typ
#import "@preview/tracoli:0.1.0": *

#add-cl-bib-resource(read("references.bib"))

#show: coli.with(
  dochead: [Long Paper],               // \dochead
  title: [The Title of the Article],
  authors: [Ann Author#super[1], Bob Author#super[2]#thanks[Corresponding author]],
  affiliations: (
    [University One \ #h(1em)#email("ann@uni-one.edu")],
    [University Two],
  ),
  abstract: [...],
  running-title: [Short Title],        // \runningtitle
  running-author: [Author and Author], // \runningauthor
  page-one-footer: [Action editor: ... Submission received: ...],
  // style: "discussion",              // class option, see below
  // manuscript: true,                 // double-spaced submission version
  // flushbottom: false,               // ragged-bottom pages
  // page-stretch: "clv2025",           // stretch exactly like the LaTeX class
)

= Introduction
As shown by @woods, ... #citet("akmajian") argue ... #citep("woods", "winograd") ...

=== A run-in C head
Text continues on the same line (no blank line after the heading).

#acknowledgments[We thank ...]

#show: appendix
= An Appendix Section      // "Appendix A: An Appendix Section"

#print-cl-bibliography()
```

Inside this repository, use `#import "lib.typ": *` (or a relative path to it)
instead of the package import. `template/blank.typ` is the minimal starting
document that `typst init` copies, and `template/main.typ` is a complete port of the official sample article
`COLI_template.tex`, and `template/main.pdf` is its output.

### What maps to what

| LaTeX (clv2025) | Typst |
| --- | --- |
| `\dochead`, `\title`, `\author`, `\affilblock`/`\affil` | `dochead:`, `title:`, `authors:`, `affiliations:` |
| `\thanks` (∗, ∗∗, †, … marks) | `#thanks[...]` |
| `\pageonefooter`, `\jvol`, `\jnum`, `\jyear` | `page-one-footer:`, `volume:`, `number:`, `year:` |
| `\section` … `\paragraph` | `=` (A head), `==` (B head), `===` (run-in C head), `====` (run-in italic D head) |
| `enumerate`, `itemize` | `+`, `-` (CL list geometry: 36pt indent, 18pt right margin) |
| `extract`, `displaytext`, `algorithm` | `#extract[...]`, `#displaytext[...]`, `#algorithm(([Step 1], [...]), ...)` |
| `acknowledgments` | `#acknowledgments[...]` |
| `\appendix`, `\appendixsection` | `#show: appendix` then `=` headings |
| `\sptitle`, `\pubinfo`, `\reviewer`, `\endbody` | `dochead:`, `pubinfo:`, `reviewer:`, `#endbody()` |
| `\bookinfo{title}{info}` | `#bookinfo[title][info]` |
| `theorem`, `lemma`, `proposition`, `corollary`, `definition`, `example`, `remark`, `notation`, `assumption`, `case`, `numtheorem` | `#theorem[...]`, `#lemma[Note][...]`, ... (see [Theorems](#theorems)) |
| `proof`, `proof*`, `solution`, `\qedhere` | `#proof[...]`, `#solution[...]`, `#qedhere` |
| `\cite` / `\citet` (natbib) | `@key` or `#citep(..)` / `#citet(..)`; also `#citeyear`, `#citename` |
| booktabs `\toprule` etc. | `toprule`, `midrule`, `bottomrule`, `cmidrule(a, b)`, `inset: booktabs-inset(..)` |

### Article types (class options)

`style:` selects the layout that `clv2025.cls` selects with a class option:

| `\documentclass[...]{clv2025}` | `style:` | Layout |
| --- | --- | --- |
| (none) | `"article"` (default) | Regular papers |
| `discussion` | `"discussion"` | Squibs and Discussions: title ragged right without the 4pc right indent, `\sptitle` with it |
| `bookreview` | `"bookreview"` | Book Review: 12pt title, bold authors, `pubinfo:`, "Reviewed by" `reviewer:`; odd running head "Book Reviews"; no copyright line or folio on page 1; italic full-width extracts |
| `brief` | `"brief"` | Briefly Noted: two columns, 9/11pt text, 9pt indent, compact lists and extracts; title block (10/11pt title, small bold authors, `pubinfo:`) above the columns; `#endbody()` ends the text with "---_Reviewer_"; odd running head = `dochead` |
| `pubrec` | `"pubrec"` | Publications Received: two columns, 9/10pt text, 10pt paragraph skip, `#bookinfo[Title][Author \ Publisher ...]` entries; odd running head = `dochead` |
| `index` | `index: true` | No effect: the class declares the option but never uses it (checked: the LaTeX output is identical with and without it). Accepted for completeness. |
| `manuscript` | `manuscript: true` | Double-spaced |

`dochead:` is `\sptitle`/`\dochead`. A book review, for example:

```typ
#show: coli.with(
  style: "bookreview",
  dochead: [Book Review],
  title: [The Title of the Reviewed Book],
  authors: [Book Author and Second Author],
  pubinfo: [(University of Somewhere) \ Cambridge, MA: The MIT Press, 2025, xii+345 pp; hardbound, ISBN ...],
  reviewer: [Reviewer Name \ University of Elsewhere],
)
```

`tests/options/` has a test document for each option in LaTeX and Typst
(generated from the same text by `make.py`), the PDFs, and side-by-side
`*-comparison.pdf` files; `run.sh` rebuilds everything.

### Flush bottom

As in LaTeX (`\flushbottom`, the class default), every full page or column
ends on the last baseline: the leftover space is distributed over the same
skips that can stretch in `clv2025.cls` (each "plus 2pt"): above headings,
around lists, display math, extracts, display text and algorithms, and around
in-text figures and tables. The last page of the
document and pages that end with `#pagebreak()` stay ragged. This is done
with the [procrustes](https://github.com/alexanderkoller/procrustes) package, which tracoli imports;
`flushbottom: false` turns it off. The glue of each kind of space is
declared once, at the end of `coli()` in `src/coli.typ`, as in the class,
e.g. `heading: (above: glue(12 * tpt, plus: 2 * tpt), below: 12 * tpt)` or
`proof: glue(6 * tpt, plus: 6 * tpt)` (`tpt` is TeX's point). Both the natural sizes and the stretch come from there; the template
code only adds the corrections between TeX's and Typst's baseline models.

`page-stretch` chooses how the leftover space is shared:

- `"balanced"` (default): the space between two paragraphs stretches too,
  as with LaTeX's `\parskip 0pt plus 1pt` (half as willing as the other
  skips; the skips above headings get the paragraph's 1pt on top, as in
  LaTeX). A page with a display and a few paragraphs then no longer puts
  nearly all its leftover space around the display.
- `"clv2025"`: exactly the glue of `clv2025.cls`, whose `\parskip` is rigid,
  so paragraphs never stretch and the leftover space goes around displays,
  headings and lists. Use this for the version you submit, so that pages look
  like those of the official LaTeX template.

The natural layout and the page breaks are the same with both settings;
only the distribution of the leftover space on full pages differs.

A heading that directly follows another heading (with no text in between)
adds no space of its own, as with LaTeX's `\@startsection` after a heading.
The 12pt below the first heading is the whole gap, and it does not stretch.
A C head (`===`) right after a heading takes back the 12pt, as
`clv2025.cls` does with `\vskip-12pt`. `tests/headings/` checks this against
LaTeX on both flush and ragged pages.

### Theorems

The theorem environments of `clv2025.cls` (amsthm with the class's "break"
style) are built on [ctheorems](https://typst.app/universe/package/ctheorems)
1.1.3: a bold heading "Theorem 1" (with an optional note: "Lemma 2 (Main
Lemma)") on a line of its own, an upright body, 6pt extra space above and
below, and a separate counter for each environment, numbered through the
whole article (not per section).

```typ
#theorem[Every tree is bipartite.] <thm:trees>
#lemma[Main Lemma][...]                 // "Lemma 1 (Main Lemma)"
#definition(numbering: none)[...]       // unnumbered "Definition"
#proof[... ]                            // italic "Proof.", QED box at the end
#proof[Proof of @thm:trees][
  ... $ a = b #qedhere $                // QED box at the right of the display
]
#solution[...]                          // "Solution." instead of "Proof."
#let conjecture = cl-theorem("conjecture", "Conjecture")   // new environment
```

The environments are `theorem`, `lemma`, `proposition`, `corollary`,
`definition`, `example`, `remark`, `notation`, `assumption`, `case` and
`numtheorem` (a second "Theorem" with its own counter), plus `proof` and
`solution`. References (`@thm:trees`) print "Theorem 1". The class has no
starred (unnumbered) variants; `numbering: none` gives one. As in the class,
the head ("Lemma 1") is bold and on a line of its own, a note ("(Main Lemma)")
is in the text font, and there is no final period. The body is set flush
left and justified like the text around it. Theorems and proofs are set in
the page's flow, not in a box: they break across pages, and the glue inside
them (around displays, lists, ...) stretches with the rest of a flush-bottom
page, as in LaTeX. As in LaTeX, a paragraph after a theorem or proof is
indented. `tests/theorems/` compares all environments with
LaTeX (`theorems-comparison.pdf`), including a theorem with a display and a
proof with displays that runs across a page break; every line starts within
0.5pt of the LaTeX line, both vertically and horizontally.

### Fonts

The template needs these fonts:

- **TeX Gyre Pagella** (text): the Palatino clone that is metrically
  equivalent to URW Palladio, which the LaTeX class uses.
  [Download](https://www.gust.org.pl/projects/e-foundry/tex-gyre/pagella)
  (take the `otf` zip).
- **TeX Gyre Cursor** (typewriter, e.g. e-mail addresses).
  [Download](https://www.gust.org.pl/projects/e-foundry/tex-gyre/cursor)
  (take the `otf` zip).
- **New Computer Modern Math** (math; the class leaves math in Computer
  Modern). It ships with Typst, so there is nothing to install.

Both TeX Gyre fonts are also in the complete TeX Gyre bundle on CTAN
([package page](https://ctan.org/pkg/tex-gyre),
[zip](https://mirrors.ctan.org/fonts/tex-gyre.zip)), and TeX Live and MacTeX
already include them (under `texmf-dist/fonts/opentype/public/tex-gyre/`).
Install the `.otf` files as system fonts, or pass that directory to Typst
with `--font-path`. Without them, Typst falls back to another font and the
layout no longer matches the journal.

## Packaging

tracoli imports `@preview/procrustes` (https://github.com/alexanderkoller/procrustes). Until that version
is on Typst Universe, install it first with procrustes's own
`scripts/make-release.sh` and `scripts/publish-local.sh`, or the tests and
templates will not compile.

The scripts in `scripts/` are the same as tracl's, for the package
`tracoli`; run them from this directory.

- `./scripts/make-release.sh 0.1.0 [--update-docs]` puts the package together
  in `release/preview/tracoli/0.1.0` (`lib.typ`, `src/`, `README.md`,
  `LICENSE`, `typst.toml` from `template/typst-template.toml`, the thumbnail,
  and `template/blank.typ` with `references.bib` as the template).
  `--update-docs` first sets the version in the import lines of
  `template/blank.typ` and this README.
- `./scripts/publish-local.sh` copies the release into Typst's local package
  directory, for `#import "@local/tracoli:0.1.0": *`.
- `./scripts/create-github.sh 0.1.0` (new fork) or
  `./scripts/add-to-github.sh 0.1.0` (existing fork in `/tmp/typst-packages`)
  push the release to a fork of `typst/packages`; the pull request is up to you.

## Bibliography

`src/coli-pergamon.typ` reimplements `compling.bst`: first author "Family,
Given", later authors "Given Family", BibTeX-style sentence casing of article
titles (done on the raw .bib text so that `{Braces}` protect case, use
`add-cl-bib-resource`), natbib-style citations without a comma before the year,
"et al." from four authors, and natbib's year compression ("Surname 2024,
2025a", "Surname (2025b,c,d)").

`tests/bib/` compares it with BibTeX on 31 entries covering all entry types in
the CL style examples: `bibtest.tex` (LaTeX, `bibtest.pdf`) vs. `bibtest.typ`
(`bibtest-typst.pdf`). The text of every citation and reference entry is
identical; only some line breaks differ.

## Verification

`tests/layout/` holds the tools used to check the layout against the LaTeX
class:

- `lines.py file.pdf [pages]` lists every text line with its baseline, x
  position, font and size.
- `compare.py ref.pdf typst.pdf` matches lines of the two PDFs and prints the
  vertical offset of each.
- `summary.py ref.pdf typst.pdf` counts the matched lines within 0.5pt and
  2pt vertically, and those that start more than 0.5pt to the left or right.
- `sidebyside.py ref.pdf typst.pdf out [dpi] [pages]` renders pages next to
  each other; `comparison.pdf` is the result for the sample article.

Page geometry, running heads, folios, title block, section heads, lists,
extracts, display text, footnotes, captions, table rows and the reference list
match the LaTeX output of `COLI_template.tex` to within about 0.3pt where the
page contents are the same; `tests/layout/comparison.pdf` shows the official
(flush-bottom) LaTeX output and the Typst output side by side. Display math
uses TeX's `\abovedisplayskip`/`\baselineskip` rules and `\jot`.

For the class options (`tests/options/`), title blocks, running heads, folios,
two-column geometry, lists and extracts were matched against LaTeX output with
the same option; `summary.py` counts the lines that agree:

| Option | Lines found in both | within 0.5pt | within 2pt |
| --- | --- | --- | --- |
| discussion | 85 of 102 | 72 | 72 |
| bookreview | 84 of 99 | 53 | 67 |
| brief | 129 of 209 | 91 | 91 |
| pubrec | 143 of 146 | 7 | 16 |

Most remaining offsets come from line breaks (a paragraph one line longer or
shorter moves everything below it), from the footnote stretch (below), and in
`pubrec` from the first page (below).

Known differences:

- **Line breaking and hyphenation** differ between TeX and Typst, so
  paragraphs sometimes break differently and page contents shift by a line.
- **Stretch on pages with footnotes.** LaTeX also stretches the space above
  the footnotes (`\skip\footins`, 23pt plus 8pt), so on such pages it gives
  most of the leftover space to that gap. Typst cannot stretch it, so the
  headings and displays on those pages get a few points more space than in
  LaTeX (up to ~8pt on page 1, which always has a footnote).
- **Publications Received, page 1.** LaTeX starts both columns 5.4pt above
  the normal first baseline (`\vskip -56.3pt` before the special title). Typst
  cannot move columns above the top margin on one page only, so on page 1 the
  columns start 5.4pt lower and may hold one line less.
- **Large operators** (∑ with limits) are a little less tall in New Computer
  Modern Math than in Computer Modern, so such displays take ~2–5pt less space.
- **Float placement.** Typst's float algorithm differs from LaTeX's; a
  bottom-placed table sits about 9pt lower than in LaTeX.
- **Indentation after displays.** LaTeX indents a paragraph that follows a
  list, display, extract or float after a blank line; Typst never indents a
  paragraph that follows a block element (it cannot tell a new paragraph from
  continued text there).
- Not implemented: `\starttwocolumn`, and the trim marks (the class never
  draws them).
