// traflush: flush-bottom pages and columns for Typst (LaTeX's \flushbottom).
//
// LaTeX fills every completed page or column down to the last baseline by
// stretching the glue on it, in proportion to the "plus" parts of the skips.
// Typst's weak fractional spacing (0.15+) shares leftover space in proportion
// to the fr weights in the same way. traflush puts such spacing exactly where
// the LaTeX class has stretchable glue, declared as `glue(12pt, plus: 2pt)`,
// with the weight equal to the glue's stretch in points.
//
// Two ways to place the stretch, which can be combined:
//
// - Automatic: with `flush-bottom(paragraphs: ..., headings: ...)`, every gap
//   between paragraphs and the space around every heading stretch. Whether a
//   gap lies inside a completed column is found by introspection (paragraph
//   start and end markers, one or two columns with a centred gutter).
// - At chosen points: the template calls `stretch-before(kind)`,
//   `stretch-after(kind)` or `run-in-start(kind)` around its own elements
//   (displays, lists, theorems, ...). The glue of each kind is declared once
//   in `flush-bottom(stretch: (kind: glue(12pt, plus: 2pt), ...))`.
//
// The last page of the document and pages that end in an explicit page break
// stay ragged.

// ---------------------------------------------------------------------------
// Configuration
// ---------------------------------------------------------------------------

// Stretch only inside flush-bottom() (which sets this to its `enabled`).
#let flush-enabled = state("traflush-enabled", false)
// > 0 inside nested layouts (footnotes, figures, ...), where no stretch is used.
#let flush-nesting = state("traflush-nesting", 0)
// The glue of each named kind of space, as declared in flush-bottom().
#let flush-stretch = state("traflush-stretch", (:))

// ---------------------------------------------------------------------------
// Glue
// ---------------------------------------------------------------------------

/// LaTeX-style glue: a natural size that can stretch by `plus` and shrink by
/// `minus`, e.g. `glue(12pt, plus: 2pt)` for TeX's `12pt plus 2pt` (in Typst
/// points). Each part is a length; em-relative lengths are resolved where the
/// space is placed. Wherever glue is expected, a plain length is the glue
/// with no stretch or shrink, as in TeX.
#let glue(natural, plus: 0pt, minus: 0pt) = {
  for (name, value) in (natural: natural, plus: plus, minus: minus) {
    assert(type(value) == length, message: "traflush: glue(...): " + name
      + " must be a length, not " + repr(value))
  }
  (traflush-glue: true, natural: natural, plus: plus, minus: minus)
}

// A glue, from a glue or a length.
#let to-glue(value) = {
  if type(value) == length { return glue(value) }
  assert(type(value) == dictionary and value.at("traflush-glue", default: false),
    message: "traflush: expected glue(...) or a length, not " + repr(value))
  value
}

// A glue, or (above: glue, below: glue) for space before and after an
// element. A single glue is used on both sides.
#let to-sides(value) = {
  if type(value) == dictionary and ("above" in value or "below" in value) {
    (above: to-glue(value.at("above", default: 0pt)), below: to-glue(value.at("below", default: 0pt)))
  } else {
    let g = to-glue(value)
    (above: g, below: g)
  }
}

// The glue of a declared kind (a name from flush-bottom's `stretch`) or a
// glue given directly, on the side "above" or "below". Call from a context.
#let glue-of(kind, side: "above") = {
  if type(kind) == str {
    let table = flush-stretch.get()
    assert(kind in table, message: "traflush: unknown kind \"" + kind
      + "\"; declare it in flush-bottom(stretch: (" + kind + ": glue(12pt, plus: 2pt)))")
    table.at(kind).at(side)
  } else {
    to-sides(kind).at(side)
  }
}

/// The natural size of a kind's glue (or of a glue), as an absolute length,
/// e.g. for an element's own `above` or `below`. Call from a context.
#let natural(kind, side: "above") = glue-of(kind, side: side).natural.to-absolute()

// The fr weight of a glue: its stretch in points. Weights only matter
// relative to each other. Call from a context.
#let weight-of(kind, side: "above") = glue-of(kind, side: side).plus.to-absolute() / 1pt

// ---------------------------------------------------------------------------
// Building blocks
// ---------------------------------------------------------------------------

// Typst's fractional spacing swallows any adjacent weak spacing, so a fixed
// skip and the stretch next to it are kept apart by a zero-height block.
#let separator = block(height: 0pt, above: 0pt, below: 0pt)

// Stretch is used only in the main flow. The decision depends on state alone
// (never on the layout position), so that it converges immediately.
#let open-here() = flush-enabled.get() and flush-nesting.get() == 0

// A huge fractional fill that keeps a page ragged: before an explicit page
// break and at the end of the document it absorbs practically all leftover
// space, so the stretches on that page get (almost) nothing.
#let ragged-fill = context {
  if open-here() { v(100000fr) }
}

#let at-top() = here().position().y <= page.margin.top + 0.5pt

// Marks paragraphs so that the automatic paragraph rule leaves them alone.
#let tagged(it) = {
  let children = it.body.fields().at("children", default: ())
  if children.len() == 0 or children.first().func() != metadata { return false }
  let value = children.first().value
  value == "traflush:skip" or (
    type(value) == dictionary and value.at("kind", default: none) == "traflush"
  )
}

/// Natural spacing only: no stretch inside `body` (footnotes, floats, the
/// bibliography, nested layouts).
#let no-flush(body) = {
  flush-nesting.update(n => n + 1)
  show par: it => if tagged(it) { it } else {
    let fields = it.fields()
    let inner = fields.remove("body")
    let original-label = fields.remove("label", default: none)
    [#par(..fields, [#metadata("traflush:skip")#inner])#original-label]
  }
  body
  flush-nesting.update(n => n - 1)
}

// ---------------------------------------------------------------------------
// Stretch at chosen points
// ---------------------------------------------------------------------------

/// The glue of `kind` (its `above` side) before the next element: the
/// natural size (plus `adjust`, e.g. a baseline correction) as weak spacing,
/// like the element's own `above`, then the stretch. No stretch at the top of
/// a page, where LaTeX discards the glue. The element's own `above` is
/// swallowed by the stretch, so it should not exceed the natural size.
#let stretch-before(kind, adjust: 0pt) = {
  context v(natural(kind) + adjust, weak: true)
  context if open-here() and not at-top() {
    separator
    v(weight-of(kind) * 1fr, weak: true)
  }
}

/// Put this at the very end of an element that is followed by
/// `stretch-after()`: it records where the element ends.
#let end-mark = [#metadata(none)<traflush-end>]

/// The stretch of `kind` (its `below` side) after the preceding element. The
/// natural size is the element's own `below` (see `natural(kind, side:
/// "below")`), which is kept; the stretch swallows the next element's `above`. Typst keeps fractional spacing at the
/// end of a page or column when the following paragraph does not fit there
/// any more, so no stretch is inserted when less than `need` is left below the
/// end of the element (marked with `end-mark`; footnotes are not counted).
#let stretch-after(kind, need: 40pt) = context {
  if not open-here() { return }
  let marks = query(selector(<traflush-end>).before(here()))
  if marks.len() == 0 { return }
  let end = marks.last().location().position()
  if page.height - page.margin.bottom - end.y >= need {
    separator
    v(weight-of(kind, side: "below") * 1fr, weak: true)
  }
}

/// Start of a run-in heading: the glue of `kind` (natural size plus
/// `adjust`, e.g. the paragraph spacing, then the stretch); the heading text that follows begins
/// the next paragraph. The zero-height block in front fixes the position on
/// which the decision is based, so that it does not depend on the decision.
#let run-in-start(kind, adjust: 0pt, need: 40pt) = {
  context v(natural(kind) + adjust, weak: true)
  context {
    separator
    // (at the top of a page, the skip is discarded like in LaTeX)
    if open-here() and not at-top() and page.height - page.margin.bottom - here().position().y >= need {
      v(weight-of(kind) * 1fr, weak: true)
      separator
    }
  }
}

// ---------------------------------------------------------------------------
// Automatic stretch between paragraphs and around headings
// ---------------------------------------------------------------------------

// Whether the gap at `here()` lies inside a completed column and can absorb
// spare height. Returns none while the layout is not settled. Call from a
// context. Columns are told apart by the page's vertical centre line.
#let open-gap(scope) = {
  let preceding = query(selector(<traflush-par-end>).before(here())).filter(it => it.value.scope == scope)
  let following = query(selector(<traflush-par-start>).after(here())).filter(it => it.value.scope == scope)
  let document-end = query(<traflush-document-end>).filter(it => it.value.scope == scope)
  let document-start = query(<traflush-document-start>).filter(it => it.value.scope == scope)
  if following.len() == 0 or document-end.len() == 0 or document-start.len() == 0 { return none }
  let end = if preceding.len() > 0 {
    preceding.last().location().position()
  } else {
    // No ordinary paragraph precedes (e.g. a heading right after the
    // abstract), so the gap starts here, unless that is the very top of the
    // flow, where a stretch must not move the text down.
    let start = document-start.first().location().position()
    let here-position = here().position()
    if here-position.page == start.page and calc.abs(here-position.y - start.y) < 1pt { return none }
    here-position
  }
  let next-location = following.first().location()
  let next = next-location.position()
  let split = page.width / 2
  let same-column = (end.x < split) == (next.x < split)
  let final = document-end.last().location().position()
  let breaks = query(selector(<traflush-flow-break>).after(here())).filter(it => it.value.scope == scope)
  if breaks.len() > 0 {
    let ends = query(selector(<traflush-par-end>).before(breaks.first().location()))
      .filter(it => it.value.scope == scope)
    if ends.len() > 0 { final = ends.last().location().position() }
  }
  // A used right column means the left one is complete, even on the
  // last page. Only the actual final column remains unstretched.
  let completed = end.page < final.page or (
    end.page == final.page and end.x < split and final.x >= split
  )
  (
    open: end.page == next.page and same-column and completed,
    heading-between: query(selector(heading).after(here()).before(next-location)).len() > 0,
  )
}

// The automatic rules: `paragraphs` is the glue between paragraphs (or
// none); `headings` maps a heading level to (above: glue, below: glue) (or
// none). Only the stretch of these glues is added here; the natural sizes are
// the template's (see `natural`). As in LaTeX, the paragraph glue is added
// above a heading and below it, on top of the heading's own glue.
#let auto-flow(body, paragraphs, headings) = context {
  let scope = here()
  // Explicit breaks end a flow segment; do not stretch its short final column.
  show pagebreak: it => [#metadata((scope: scope))<traflush-flow-break>#it]
  show colbreak: it => [#metadata((scope: scope))<traflush-flow-break>#it]
  show figure: it => no-flush(it)
  show footnote.entry: it => no-flush(it)
  show list: it => no-flush(it)
  show enum: it => no-flush(it)
  show table: it => no-flush(it)
  show block: it => no-flush(it)
  show box: it => no-flush(it)

  // Headings carry stretchable space above and below, only inside a
  // completed column. A weak fractional space replaces the weak spaces next
  // to it, which would drop the natural skips (the heading's block spacing
  // and the paragraph spacing). A zero-height block between it and the
  // heading keeps the heading's own skip, so the natural skip and the stretch
  // add up. The separator below is sticky like the heading, so that a heading
  // is never stranded at the bottom of a column. (A sticky separator above
  // makes the layout oscillate.)
  let separator(sticky) = block(height: 0pt, above: 0pt, below: 0pt, sticky: sticky)
  show heading: it => if headings == none { it } else {
    let stretch = to-sides(if type(headings) == function { headings(it.level) } else { headings.at(str(it.level)) })
    let extra() = if paragraphs == none { 0 } else { weight-of(paragraphs) }
    context {
      let gap = open-gap(scope)
      if gap != none and gap.open {
        v((weight-of(stretch) + extra()) * 1fr, weak: true)
        separator(false)
      }
    }
    it
    context {
      let gap = open-gap(scope)
      if gap != none and gap.open {
        separator(true)
        v((weight-of(stretch, side: "below") + extra()) * 1fr, weak: true)
      }
    }
  }

  show par: it => {
    // The inline marker also guards against applying this transformation again
    // when Typst sees the reconstructed paragraph. Keep original par labels.
    if tagged(it) {
      it
    } else {
      let fields = it.fields()
      let original = fields.remove("body")
      let original-label = fields.remove("label", default: none)
      [#par(..fields, [#metadata((kind: "traflush", scope: scope))<traflush-par-start>#original#metadata((kind: "traflush", scope: scope))<traflush-par-end>])#original-label]
      if paragraphs != none {
        context {
          let gap = open-gap(scope)
          // A fractional gap would suppress a heading's larger block.above, so
          // gaps around headings are stretched by the heading rule above.
          if gap != none and gap.open and not gap.heading-between {
            // Weak fractional space suppresses the natural par.spacing.
            // Restore that minimum explicitly, only for an internal gap.
            v(par.spacing)
            v(weight-of(paragraphs) * 1fr, weak: true)
          }
        }
      }
    }
  }
  [#metadata((scope: scope))<traflush-document-start>]
  body
  [#metadata((scope: scope))<traflush-document-end>]
}

// ---------------------------------------------------------------------------
// Entry point
// ---------------------------------------------------------------------------

/// Flush-bottom layout for the body. Use as `#show: flush-bottom.with(...)`.
///
/// - `stretch`: the glue of each named kind of space that the template
///   places with `stretch-before`, `stretch-after` and `run-in-start`, e.g.
///   `(display: glue(12pt, plus: 2pt), proof: glue(6pt, plus: 6pt))`. A kind
///   can have different glue above and below: `(above: glue(14pt, plus:
///   2pt), below: glue(12pt, plus: 2pt))`. A plain length is rigid glue.
/// - `paragraphs`: the glue between consecutive paragraphs (LaTeX's
///   `\parskip`, e.g. `glue(0pt, plus: 1pt)`), or none for no stretch there.
/// - `headings`: the glue around headings, as a function from a heading
///   level to `(above: glue, below: glue)` or a dictionary with the levels as
///   keys ("1", "2", ...), or none. Only for templates that do not place
///   heading stretch themselves.
/// - `enabled`: false gives natural spacing everywhere.
#let flush-bottom(body, enabled: true, stretch: (:), paragraphs: none, headings: none) = {
  assert(sys.version >= version(0, 15, 0),
    message: "traflush needs Typst 0.15 or newer (weak fractional spacing).")
  flush-enabled.update(enabled)
  flush-stretch.update(stretch.pairs().map(((kind, value)) => (kind, to-sides(value))).to-dict())
  if paragraphs != none { paragraphs = to-glue(paragraphs) }
  if enabled and (paragraphs != none or headings != none) {
    // The automatic rules find the completed columns by introspection, so
    // the last column and columns before a break never get stretch anyway.
    auto-flow(body, paragraphs, headings)
  } else {
    // Only the stretch at chosen points: a huge fill keeps the last page and
    // pages ending in a page break ragged.
    show pagebreak: it => { ragged-fill; it }
    body
    ragged-fill
  }
  flush-enabled.update(false)
}
