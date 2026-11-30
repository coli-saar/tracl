# traflush: flush-bottom pages for Typst

traflush makes every completed page or column end on the last baseline, like
LaTeX's `\flushbottom`. The leftover space is shared out over the places where
the LaTeX class has stretchable glue, in proportion to how much each one
stretches. The last page of the document, and pages that end with
`#pagebreak()`, stay ragged.

It is the flush-bottom engine of tracl (ACL papers, two columns) and tracoli
(Computational Linguistics, one or two columns). It needs Typst 0.15 or newer,
because it relies on weak fractional spacing.

```typ
#import "@preview/traflush:0.1.0": *
#show: flush-bottom.with(
  paragraphs: glue(0pt, plus: 1pt),           // \parskip
  stretch: (                                  // named kinds, used below
    display: glue(12pt, plus: 2pt),
    proof: glue(6pt, plus: 6pt),
    extract: (above: glue(14pt, plus: 2pt), below: glue(12pt, plus: 2pt)),
  ),
)
```

## Glue

Space is declared as LaTeX glue: a natural size, how much it can stretch
(`plus`) and how much it can shrink (`minus`). TeX's `12pt plus 2pt minus
1pt` is `glue(12pt, plus: 2pt, minus: 1pt)`. Wherever glue is expected, a
plain length such as `12pt` is the glue that neither stretches nor shrinks,
as in TeX, much as Typst's `stroke` takes a plain length or a richer value.

The parts are Typst lengths. Relative ones (`1.2em`) are resolved where the
space is placed, against the font there. Typst has no `ex`; a template that
copies `ex`-based glue from a LaTeX class defines it as a length, e.g.
`let ex = 4.9pt`, and writes `glue(2 * ex, plus: 0.5 * ex)`. Note that
Typst's `pt` is TeX's `bp`; for TeX points use `72 / 72.27 * 1pt`.

When a page is too short, TeX shares the missing height out over all glue on
the page in proportion to the stretch components. Typst's fractional spacing
(`v(2fr)`) is shared out the same way, in proportion to its weights. traflush
turns the stretch of each glue into such a weight.

The shrink component is accepted and kept, but not used yet: see
[Differences from TeX](#differences-from-tex).

## Declaring the glue

There are two ways to place it.

**Automatically** for paragraphs and headings, which suits a class whose
`\parskip` stretches (ACL):

- `paragraphs: glue(0pt, plus: 1pt)` stretches every gap between two
  paragraphs.
- `headings: ("1": (above: glue(10pt, plus: 2.5pt), below: glue(7pt, plus:
  1.5pt)), ...)` stretches the space above and below each heading, by level (a dictionary
  with keys "1", "2", ..., or a function from the level). As in LaTeX, the
  paragraph glue is added on both sides of a heading. Use it only if the
  template does not place heading stretch itself.

Here traflush adds only the stretch. The natural sizes are the template's own
(heading `above`/`below`, `par.spacing`).

Whether a gap lies inside a completed column is found by introspection.
Paragraphs carry start and end markers, and a gap stretches only if both sides
are on the same page and in the same column, and that column is complete.
Columns are told apart by the page's vertical centre line, which fits one
column, or two columns with a centred gutter. Lists, enums, tables, figures,
footnotes, blocks and boxes keep their natural spacing.

**At chosen points**, for the template's own elements (displays, lists,
theorems, extracts, ...). Declare each kind in `stretch:`, either one glue
for both sides or `(above: glue, below: glue)`, then call:

- `stretch-before(kind, adjust: 0pt)` before an element: the natural size of
  the kind's `above` glue plus `adjust` (e.g. a baseline correction), then its
  stretch. There is no stretch at the top of a page, where LaTeX discards the
  glue. The element's own `above` should not exceed that size.
- `end-mark` at the very end of the element, then `stretch-after(kind)` after
  it: the stretch of the `below` glue. The natural size is the element's own
  `below`. The stretch is left out when less than `need` (40pt by default)
  remains below the element. This is needed because Typst keeps fractional
  space at the end of a column when the next paragraph does not fit.
- `run-in-start(kind, adjust: 0pt)` before a run-in heading, whose text starts
  the next paragraph.
- `natural(kind, side: "above")` (in a context): the natural size of a kind's
  glue as a length, for the element's own `above` and `below`.

Instead of a kind name, these also take a glue directly:
`stretch-before(glue(12pt, plus: 2pt))`.

Here a stretch is used whenever traflush is enabled and the point is in the
main flow. Inside `no-flush(...)` it is not. The last page and pages before
`#pagebreak()` are kept ragged by a huge fill (`100000fr`) placed at the end,
which absorbs practically all of their leftover space.

Both ways can be combined. An unknown kind is an error, so a typo does not
silently remove the stretch.

## Other helpers

- `no-flush(body)`: natural spacing inside `body`, e.g. footnotes, floats and
  the bibliography.
- `separator`: a zero-height block. Fractional spacing swallows any weak
  spacing next to it, so a fixed skip and a stretch must be kept apart by one.
- `at-top()` (in a context): whether the current position is at the top of
  the page.
- `flush-bottom(enabled: false)`: natural spacing everywhere, e.g. for a
  template option. Outside `flush-bottom`, nothing stretches.

## Differences from TeX

- Glue in Typst can stretch without limit. TeX stops at a badness limit and
  reports an underfull page. A page with very little stretchable space will
  therefore have large gaps instead of a warning.
- Glue never shrinks. TeX can fit one more line on a page by shrinking the
  `minus` parts of the glue on it, and it does so when that is cheaper (lower
  badness) than breaking earlier and stretching. In Typst, page breaks are
  decided before fractional space is shared out, and fractional space only
  grows, so shrinking means laying the page out at the shrunk sizes and
  giving space back afterwards. That part is possible. But TeX's choice
  between shrinking and stretching is made page by page and moves lines
  between pages, so each page's choice changes the next page. traflush would
  have to settle one more page per layout iteration, and Typst stops after
  five. Always shrinking when a line can be gained is possible, but it would
  break pages differently from LaTeX wherever LaTeX prefers to stretch.
- Footnote heights are not known to traflush, so `stretch-after`'s `need`
  check ignores them.
- A decision whether to stretch must never depend on its own output, or the
  layout does not converge. traflush's helpers take care of this. Keep it in
  mind when writing your own.

## Development

The package lives in the `traflush/` directory of the tracl repository.

```sh
cd traflush
./scripts/make-release.sh 0.1.0   # builds release/preview/traflush/0.1.0
./scripts/publish-local.sh        # installs it on this machine
```

`publish-local.sh` installs the release under both `@local` and `@preview`.
tracl and tracoli import `@preview/traflush:...`, and Typst looks in the local
data directory before downloading, so this lets them use a version that is
not on Typst Universe yet. `create-github.sh` and `add-to-github.sh` prepare
the pull request to Typst Universe, as for tracl.

The regression tests are those of the two templates (`tests/flushbottom/` in
tracl, `coli/tests/` in tracoli).

## License

Apache-2.0.
