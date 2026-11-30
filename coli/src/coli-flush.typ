// Flush-bottom pages for a single-column flow (LaTeX's \flushbottom).
//
// LaTeX fills every completed page down to the last baseline by stretching
// the glue on the page. In clv2025.cls only a few skips can stretch, each by
// "plus 2pt": above headings, around lists and displays, and around in-text
// floats; paragraphs (\parskip 0pt) never stretch. We mimic this with weak
// fractional spacing (Typst 0.15+) at exactly these places, so that the
// leftover space of a page is distributed over them. The last page of the
// document and pages ending in an explicit page break stay ragged.

#let flush-enabled = state("coli-flush-enabled", true)
// > 0 while we are inside a nested layout (footnote, figure, ...), where
// fractional spacing must not be used.
#let flush-nesting = state("coli-flush-nesting", 0)

#let no-flush(body) = {
  flush-nesting.update(n => n + 1)
  body
  flush-nesting.update(n => n - 1)
}

#let separator = block(height: 0pt, above: 0pt, below: 0pt)

// Fractional spacing is used only in the main flow. The decision depends on
// state alone (never on the layout position), so it converges immediately.
#let open-here() = flush-enabled.get() and flush-nesting.get() == 0

// A huge fractional fill that keeps a page ragged: before an explicit page
// break and at the end of the document it absorbs practically all leftover
// space, so the small stretches on that page get (almost) nothing, just as
// LaTeX leaves the last page of a document ragged.
#let ragged-fill = context {
  if open-here() { v(100000fr) }
}

#let at-top() = here().position().y <= page.margin.top + 0.5pt

// Typst's fractional spacing swallows any adjacent weak spacing, so the fixed
// skip and the stretch are kept apart by a zero-height block. The decision
// whether to stretch is made at a point whose position does not depend on the
// stretch itself, so layout converges.

/// The fixed skip `above` (weak, as the element's own `above`) plus 2pt of
/// stretch before the next element. No stretch at the top of a page, where
/// LaTeX discards the glue. The element's `above` is then swallowed by the
/// stretch, so it should not exceed `above`.
#let stretch-before(above, weight: 2) = {
  v(above, weak: true)
  context if open-here() and not at-top() {
    separator
    v(weight * 1fr, weak: true)
  }
}

/// Put this at the very end of an element that is followed by
/// `stretch-after()`: it records where the element ends.
#let end-mark = [#metadata(none)<coli-flush-end>]

/// Stretch after the preceding element (whose `below` is kept); swallows the
/// next element's `above`. Typst keeps fractional spacing at the end of a
/// page or column when the following paragraph does not fit there any more,
/// so no stretch is inserted when less than `need` is left below the end of
/// the element (marked with `end-mark`; footnotes are not taken into account).
#let stretch-after(weight: 2, need: 40pt) = context {
  if not open-here() { return }
  let marks = query(selector(<coli-flush-end>).before(here()))
  if marks.len() == 0 { return }
  let end = marks.last().location().position()
  if page.height - page.margin.bottom - end.y >= need {
    separator
    v(weight * 1fr, weak: true)
  }
}

/// Start of a run-in heading: the skip `above` (including the paragraph
/// spacing `gap`) and the stretch, then the heading text that begins the next
/// paragraph (without first-line indent, since it follows a block). The
/// leading zero-height block fixes the position on which the decision is
/// based, so that it does not depend on the decision.
#let run-in-start(above, gap, indent, weight: 2, need: 40pt) = {
  v(above - gap, weak: true)
  context {
    separator
    let active = open-here()
    // (at the top of a page, the skip is discarded like in LaTeX)
    if active and not at-top() and page.height - page.margin.bottom - here().position().y >= need {
      v(weight * 1fr, weak: true)
      separator
    }
  }
}

/// Wraps the document. Pages ending in an explicit page break and the last
/// page stay ragged.
#let flush-bottom(enabled: true, body) = {
  flush-enabled.update(enabled)
  show pagebreak: it => { ragged-fill; it }
  body
  ragged-fill
}
