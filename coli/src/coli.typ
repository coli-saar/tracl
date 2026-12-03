// Typst template for the journal Computational Linguistics (MIT Press / ACL).
// Modeled after the official LaTeX class clv2025.cls; see ../README.md.
//
// All lengths that come from the LaTeX class are given in TeX points (tpt);
// Typst's `pt` is a PostScript point (1/72 in), TeX's is 1/72.27 in.

#import "coli-pergamon.typ": cl-refsection
#import "@preview/ctheorems:1.1.3": thmenv, thmcounters, thm-qed-show, thm-qed-done, thm-qed-symbol, thm-has-qedhere, qedhere
#import "@preview/procrustes:0.1.0": flush-bottom, glue, natural, stretch-before, stretch-after, run-in-start, no-flush, at-top, end-mark, separator as flush-separator, flush-enabled

// Paragraphs inside blocks, cells, footnotes and the like get no paragraph
// stretch. They are recognized by an otherwise unused style, like procrustes
// does for nested layouts (whose own value is also recognized).
#let nested-flag = 0.000321pt
#let procrustes-nested-flag = 0.000123pt

#let tpt = 72 / 72.27 * 1pt

// Fonts. clv2025.cls uses Palatino (URW Palladio) for text, Helvetica for
// sans-serif, Courier (Nimbus Mono) for typewriter, and Computer Modern math.
#let cl-serif = ("TeX Gyre Pagella", "Libertinus Serif")
#let cl-sans = ("TeX Gyre Heros", "Libertinus Sans")
#let cl-mono = ("TeX Gyre Cursor", "DejaVu Sans Mono")
#let cl-math = ("New Computer Modern Math",)

// Font sizes (size, baselineskip) from clv2025.cls.
#let normalsize = (10 * tpt, 12 * tpt)
#let small = (9 * tpt, 10 * tpt)
#let footnotesize = (8 * tpt, 9 * tpt)
#let large = (12 * tpt, 13 * tpt)
#let Large = (16 * tpt, 20 * tpt)
#let LARGE = (17 * tpt, 20 * tpt)

// Page geometry, measured from the PDF that clv2025.cls produces:
// 6.75in x 10in trim, 32pc text width, 49.61pc text height.
#let page-width = 6.75in
#let page-height = 10in
#let text-width = 32 * 12 * tpt
#let text-height = 595.32 * tpt
#let margin-left = 54.27 * tpt
#let margin-top = 68.18 * tpt
#let top-skip = 7 * tpt
#let head-sep = 31 * tpt
#let foot-skip = 36 * tpt
#let par-indent = 18 * tpt

// Every line box is `top-skip` high above the baseline and has no depth, so
// that baselines sit on a grid exactly like TeX's \baselineskip.
#let lines(size, skip, top: top-skip) = (
  text-args: (size: size, top-edge: top, bottom-edge: "baseline"),
  leading: skip - top,
)

// Set the font size and baselineskip for a block of content.
#let fontsize(sz, body, top: top-skip) = {
  let (size, skip) = sz
  set text(size: size, top-edge: top, bottom-edge: "baseline")
  set par(leading: skip - top, spacing: skip - top)
  body
}

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

#let in-appendix = state("coli-appendix", false)

// Article types (class options of clv2025.cls). "brief" (Briefly Noted) and
// "pubrec" (Publications Received) are the two-column "short paper" layouts.
#let styles = ("article", "discussion", "bookreview", "brief", "pubrec")

#let style-config(style) = {
  assert(style in styles, message: "coli: unknown style " + repr(style) + "; use one of " + styles.join(", "))
  let short = style in ("brief", "pubrec")
  let ns = if style == "brief" { (9 * tpt, 11 * tpt) } else if style == "pubrec" { (9 * tpt, 10 * tpt) } else { normalsize }
  (
    style: style,
    normalsize: ns,
    columns: if short { 2 } else { 1 },
    par-indent: if short { 9 * tpt } else { 18 * tpt },
    // \parskip: 10pt in pubrec, 0pt otherwise
    parskip: if style == "pubrec" { 10 * tpt } else { 0pt },
    display-skip: if short { 11 * tpt } else { 12 * tpt },
    list: if style == "brief" {
      (topsep: 5 * tpt, margins: (25 * tpt, 25 * tpt, 25 * tpt), labelsep: 13 * tpt, right: 0pt, itemsep: 3 * tpt)
    } else {
      (topsep: 12 * tpt, margins: (36 * tpt, 14 * tpt, 8 * tpt), labelsep: 18 * tpt, right: 18 * tpt, itemsep: 6 * tpt)
    },
    // \extractfont and the skips around extract
    extract: if style == "brief" {
      (above: 4 * tpt, below: 3 * tpt, size: small, left: 2 * 12 * tpt, right: 0pt, italic: false, ragged: false)
    } else if style == "bookreview" {
      (above: 12 * tpt, below: 12 * tpt, size: ns, left: 0pt, right: 0pt, italic: true, ragged: false)
    } else {
      (above: 14 * tpt, below: 12 * tpt, size: small, left: 1.5 * 12 * tpt, right: 1.5 * 12 * tpt, italic: false, ragged: true)
    },
  )
}
#let config = state("coli-config", style-config("article"))
#let reviewer-state = state("coli-reviewer", none)
#let manuscript-state = state("coli-manuscript", false)

// ---------------------------------------------------------------------------
// Inline helpers
// ---------------------------------------------------------------------------

/// E-mail address in typewriter font, linked (\email in clv2025).
#let email(address) = link("mailto:" + address, text(font: cl-mono, address))

// Footnote symbols used on the title page (\fnsymbol in clv2025.cls).
#let fn-symbols = ("∗", "∗∗", "†", "‡", "§", "‖", "#", "∗∗∗", "††", "‡‡")
#let thanks-numbering(n) = fn-symbols.at(calc.rem(n - 1, fn-symbols.len()))

/// A title-page footnote with symbol marks (\thanks): ∗, ∗∗, †, ...
#let thanks(body) = footnote(numbering: thanks-numbering, body)

// ---------------------------------------------------------------------------
// Running heads and folios
// ---------------------------------------------------------------------------

#let make-header(style, dochead, running-title, running-author, volume, number) = context {
  let p = here().page()
  if p == 1 { return }
  set text(size: small.at(0), top-edge: top-skip, bottom-edge: "baseline")
  if calc.even(p) {
    [Computational Linguistics #h(1fr) Volume #volume, Number #number]
  } else if style == "bookreview" {
    [#h(1fr) Book Reviews]
  } else if style in ("brief", "pubrec") {
    [#h(1fr) #dochead]
  } else {
    [#running-author #h(1fr) #running-title]
  }
}

#let make-footer(style, year, copyright, normalsize) = context {
  let p = here().page()
  if p == 1 and style in ("article", "discussion") {
    // \ps@titlepage: copyright line instead of the folio
    set text(size: footnotesize.at(0), top-edge: top-skip, bottom-edge: "baseline")
    if copyright != none { copyright } else { [© #year Association for Computational Linguistics] }
  } else if p == 1 and style == "bookreview" {
    // \ps@empty: the folio is dropped below the trim
  } else {
    set text(size: normalsize.at(0), top-edge: top-skip, bottom-edge: "baseline")
    let n = counter(page).display()
    if calc.even(p) { [#n #h(1fr)] } else { [#h(1fr) #n] }
  }
}


// ---------------------------------------------------------------------------
// Display math spacing as in TeX: \abovedisplayskip/\belowdisplayskip plus
// \baselineskip glue (with \lineskip 1pt when the display is tall or deep).
// Our text lines have no depth, so we compute the TeX distances from the
// height h and depth d of the display and convert them into block spacing.
// ---------------------------------------------------------------------------

// The \baselineskip around displays in the main text (set by coli()).
#let display-bskip = state("coli-display-bskip", 12 * tpt)

// The block spacing above and below a display. Call from a context.
#let display-spacing(it, skip: auto, bskip: auto, line-top: top-skip, prev-depth: 2 * tpt) = {
  // the natural size of the "display" glue (\abovedisplayskip)
  let skip = if skip == auto { natural("display") } else { skip }
  let bskip = if bskip == auto { display-bskip.get() } else { bskip }
  let probe = 1000pt
  let total = measure(it).height
  // depth below the baseline: a box with the display, next to a very tall strut
  let d = measure({
    set text(top-edge: "baseline", bottom-edge: "baseline")
    box(height: probe)
    box(it)
  }).height - probe
  let h = total - d
  // TeX: baseline distance = skip + max(bskip, depth above + lineskip + height below)
  (
    skip: skip,
    above: skip + calc.max(bskip, prev-depth + 1 * tpt + h) - h,
    below: skip + calc.max(bskip, d + 1 * tpt + line-top) - d - line-top,
  )
}

// Marks the end of a theorem or proof body.
#let theorem-end-mark = [#metadata("coli-thm-end")<coli-thm-end>]

// Whether the display here ends a theorem or proof: the next theorem end
// comes before any further paragraph, display or figure. (Document order
// only, so that the answer does not depend on the layout.)
#let display-ends-theorem() = {
  let ends = query(selector(<coli-thm-end>).after(here(), inclusive: false))
  if ends.len() == 0 { return false }
  let material = selector.or(<coli-par-end>, math.equation.where(block: true), figure)
  query(material.after(here(), inclusive: false).before(ends.first().location())).len() == 0
}

#let display-math(it, skip: auto, bskip: auto, line-top: top-skip, prev-depth: 2 * tpt, stretch: true) = context {
  let (skip, above, below) = display-spacing(it, skip: skip, bskip: bskip, line-top: line-top, prev-depth: prev-depth)
  // At the end of a theorem, the theorem places the space below the display
  // (and its stretch), after its own end.
  let last = stretch and display-ends-theorem()
  // The space below is reported after every display, and the theorem checks
  // by itself whether a display ends it (see theorem-skip-below). If only a
  // display that knows it ends a theorem reported it, the theorem's skip
  // would wait for that display's own check, one layout pass later, and the
  // two layers of introspection, plus the stretch decisions on flush-bottom
  // pages, can exceed Typst's five layout passes.
  let reported = below
  if last { below = 0pt }
  if stretch { stretch-before("display", adjust: above - skip) }
  block(above: above, below: below, width: 100%, {
    if thm-has-qedhere(it) {
      // \qedhere in a proof: the QED box at the right margin, on this line
      show metadata.where(value: "thm-qedhere"): none
      grid(columns: (1fr, auto, 1fr), align: (auto, auto, right + horizon), [], it, context {
        if thm-qed-done.get() == false { thm-qed-show }
      })
    } else { it }
    if stretch { end-mark }
  })
  if stretch [#metadata(reported)<coli-display-below>]
  if stretch and not last { stretch-after("display") }
}

// ---------------------------------------------------------------------------
// Lists (clv2025 \enumerate and \itemize: labels hang 18pt left of the text,
// text indented 36pt at the first level, right margin 18pt, 6pt between items,
// 12pt above and below the list).
// ---------------------------------------------------------------------------

#let list-depth = state("coli-list-depth", 0)

#let render-items(items, labels) = {
  context {
    let depth = list-depth.get()
    let cfg = config.get()
    let lc = cfg.list
    let normalsize = cfg.normalsize
    let left-margin = lc.margins.at(calc.min(depth, 2))
    let item-sep = if depth == 0 { lc.itemsep } else { 0pt }
    let topsep = if depth == 0 { natural("list") } else { 0pt }
    list-depth.update(d => d + 1)
    if depth == 0 { stretch-before("list", adjust: normalsize.at(1) - top-skip) }
    block(
      above: topsep + normalsize.at(1) - top-skip,
      below: topsep + normalsize.at(1) - top-skip,
      inset: (left: left-margin, right: lc.right),
      {
        // \listfont is \raggedright
        set par(first-line-indent: 0pt, justify: false)
        set text(hyphenate: false)  // \raggedright: TeX hardly ever hyphenates
        for (i, item) in items.enumerate() {
          block(
            above: item-sep + normalsize.at(1) - top-skip,
            below: item-sep + normalsize.at(1) - top-skip,
            {
              place(top + left, dx: -lc.labelsep - 40 * tpt,
                box(width: 40 * tpt - 1.4 * tpt, align(right, labels.at(i))))
              no-flush(item.body)
            },
          )
        }
        if depth == 0 { end-mark }
      },
    )
    if depth == 0 { stretch-after("list") }
    list-depth.update(d => d - 1)
  }
}

#let bullet = [#box(move(dy: 1.8 * tpt, circle(radius: 1.75 * tpt, fill: black, stroke: none)))#h(-1.5 * tpt)]

#let show-list(it) = {
  let depth-labels = (bullet, text(weight: "bold")[--], [∗], [·])
  context {
    let d = list-depth.get()
    let lab = if it.marker != auto and type(it.marker) != array and type(it.marker) != function {
      it.marker
    } else {
      depth-labels.at(calc.min(d, 3))
    }
    render-items(it.children, it.children.map(_ => lab))
  }
}

#let show-enum(it) = context {
  let d = list-depth.get()
  let default-numbering = ("1.", "(a)", "i.", "A.").at(calc.min(d, 3))
  let numbering = if it.numbering == "1." { default-numbering } else { it.numbering }
  let n = if it.start == auto { 1 } else { it.start }
  let labels = ()
  for item in it.children {
    if item.number not in (none, auto) { n = item.number }
    labels.push(std.numbering(numbering, n))
    n += 1
  }
  render-items(it.children, labels)
}

// ---------------------------------------------------------------------------
// Display environments
// ---------------------------------------------------------------------------

/// Quotation-like extract (\begin{extract}): small type, indented 1.5pc on
/// both sides, ragged right.
#let extract(body, source: none) = context {
  let cfg = config.get()
  let ec = cfg.extract
  stretch-before("extract", adjust: ec.size.at(1) - top-skip)
  block(
    above: natural("extract") + ec.size.at(1) - top-skip,
    below: natural("extract", side: "below") + cfg.normalsize.at(1) - top-skip,
    inset: (left: ec.left, right: ec.right),
    {
      set par(first-line-indent: (amount: cfg.par-indent, all: false), justify: not ec.ragged)
      set text(hyphenate: false) if ec.ragged
      set text(style: "italic") if ec.italic
      fontsize(ec.size, body)
      if source != none { fontsize(cfg.normalsize, text(style: "normal")[#linebreak()---#source]) }
      end-mark
    },
  )
  stretch-after("extract")
}

/// Displayed text (\begin{displaytext}): flush left with hanging indent.
#let displaytext(body) = context {
  let normalsize = config.get().normalsize
  stretch-before("displaytext", adjust: normalsize.at(1) - top-skip)
  block(
    above: natural("displaytext") + normalsize.at(1) - top-skip,
    below: natural("displaytext", side: "below") + normalsize.at(1) - top-skip,
    {
      set par(first-line-indent: 0pt, hanging-indent: 18 * tpt)
      body
      end-mark
    },
  )
  stretch-after("displaytext")
}

/// Labeled steps (\begin{algorithm} ... \item[Step 1] ...). Pass pairs
/// (label, body).
#let algorithm(..steps) = context {
  let normalsize = config.get().normalsize
  stretch-before("algorithm", adjust: normalsize.at(1) - top-skip)
  block(
  above: natural("algorithm") + normalsize.at(1) - top-skip,
  below: natural("algorithm", side: "below") + normalsize.at(1) - top-skip,
  {
    set par(first-line-indent: 0pt)
    for (i, (label, body)) in steps.pos().enumerate() {
      block(above: 6 * tpt + normalsize.at(1) - top-skip, below: 6 * tpt + normalsize.at(1) - top-skip)[*#label:* #body]
    }
    end-mark
  },
  )
  stretch-after("algorithm")
}

/// Acknowledgments section (\begin{acknowledgments}).
#let acknowledgments(body) = context {
  let normalsize = config.get().normalsize
  let par-indent = config.get().par-indent
  stretch-before("acknowledgments", adjust: normalsize.at(1) - top-skip)
  block(above: natural("acknowledgments") + normalsize.at(1) - top-skip, below: 2 * tpt + small.at(1) - top-skip, sticky: true,
    text(weight: "bold")[Acknowledgments])
  set par(first-line-indent: (amount: par-indent, all: false), justify: false)
  set text(hyphenate: false)  // \raggedright: TeX hardly ever hyphenates
  fontsize(small, body)
}

/// An entry of a "Publications Received" list (\bookinfo): the title in bold,
/// then the information (authors, publisher, ...) on the following lines.
#let bookinfo(title, info) = context {
  let cfg = config.get()
  // \bookinfospace (10pt) after the entry, on top of \parskip
  block(below: 10 * tpt + cfg.normalsize.at(1) - top-skip + cfg.parskip, {
    set par(first-line-indent: 0pt, justify: false)
    set text(hyphenate: false)  // \raggedright: TeX hardly ever hyphenates
    strong(title)
    linebreak()
    info
  })
}

/// The reviewer's name at the end of a "Briefly Noted" text (\endbody):
/// "---_Reviewer_". Put it directly after the last word of the text.
#let endbody() = context {
  let r = reviewer-state.get()
  if r != none and config.get().style != "bookreview" [---#emph(r)]
}

// ---------------------------------------------------------------------------
// Theorems (amsthm with the "break" style of clv2025.cls), built on ctheorems:
// bold "Theorem 1 (Note)" on its own line, upright body, \topsep (6pt plus
// 2pt) above and below, one counter per environment (not per section).
// ---------------------------------------------------------------------------

// amsthm's \openbox: a 0.6em x 0.675em square in a 0.77778em box
#let qed-symbol = box(width: 0.77778em, align(center,
  box(rect(width: 0.6em + 0.4 * tpt, height: 0.675em, stroke: 0.4 * tpt))))

// An empty paragraph after a theorem, so that the next paragraph is indented
// as in LaTeX (Typst indents only paragraphs that follow a paragraph). The
// skip below the theorem comes after it, as weak spacing, so that it
// collapses with the skip above a following theorem or heading.
// (It ends with the marker that the paragraph rule of `coli` looks for, so
// that it is not marked as a paragraph: the paragraph after the theorem gets
// no paragraph stretch, only the theorem's own.)
#let indent-next = par(spacing: 0pt, leading: 0pt, first-line-indent: 0pt,
  text(size: 0pt, top-edge: 0pt, bottom-edge: 0pt, box()) + metadata("coli-par-end"))

// The head and the body are set in the page's flow, not in a block, so that
// a theorem breaks across pages and the glue in it (around displays, lists,
// ...) stretches with the page, as in LaTeX. A zero-height block in front
// keeps the head's paragraph from being indented; one at the end replaces
// the paragraph spacing after the body (a block's spacing takes precedence
// over it), so that only the skip below remains.
#let theorem-start(kind, adjust) = {
  stretch-before(kind, adjust: adjust)
  block(above: natural(kind) + adjust, below: 0pt, height: 0pt, width: 100%)
}
#let theorem-end = block(above: 0pt, below: 0pt, height: 0pt, width: 100%)

// The skip after a theorem or proof: its own, or the one below a display that
// ends it (reported by the display), whichever is larger (LaTeX's
// \addvspace). Call from a context at the start of the theorem.
#let theorem-skip-below(kind, adjust) = {
  let skip = natural(kind, side: "below") + adjust
  let ends = query(selector(<coli-thm-end>).after(here()))
  if ends.len() == 0 { return skip }
  let displays = query(selector(<coli-display-below>).after(here()).before(ends.first().location()))
  if displays.len() == 0 { return skip }
  // (Only a display at the very end counts: no paragraph, display or figure
  // comes between it and the end of the theorem. Document order only, like
  // display-ends-theorem.)
  let display = displays.last()
  let material = selector.or(<coli-par-end>, math.equation.where(block: true), figure)
  if query(material.after(display.location(), inclusive: false).before(ends.first().location())).len() > 0 { return skip }
  calc.max(skip, display.value)
}

#let theorem-format(head) = (name, number, body, ..args) => context {
  let cfg = config.get()
  let adjust = cfg.normalsize.at(1) - top-skip
  theorem-start("theorem", adjust)
  // amsthm style "break" of clv2025: bold head, the note in the text font,
  // no final punctuation, the body on a new line
  strong[#head#if number != none [ #number]]
  if name != none [ (#name)]
  linebreak()
  body
  end-mark
  theorem-end-mark
  theorem-end
  stretch-after("theorem")
  indent-next
  v(theorem-skip-below("theorem", adjust), weak: true)
}

/// A theorem-like environment in the CL style, e.g.
/// `#let conjecture = cl-theorem("conjecture", "Conjecture")`.
/// Use as `#theorem[...]`, `#theorem[Note][...]` for "Theorem 1 (Note)", and
/// `#theorem(numbering: none)[...]` for an unnumbered one.
#let cl-theorem(identifier, head) = thmenv(identifier, none, none, theorem-format(head)).with(
  supplement: head, numbering: "1")

#let theorem = cl-theorem("theorem", "Theorem")
#let lemma = cl-theorem("lemma", "Lemma")
#let proposition = cl-theorem("proposition", "Proposition")
#let corollary = cl-theorem("corollary", "Corollary")
#let definition = cl-theorem("definition", "Definition")
#let example = cl-theorem("example", "Example")
#let remark = cl-theorem("remark", "Remark")
#let notation = cl-theorem("notation", "Notation")
#let assumption = cl-theorem("assumption", "Assumption")
#let case = cl-theorem("case", "Case")
/// \numtheorem: "Theorem" with a counter of its own
#let numtheorem = cl-theorem("numtheorem", "Theorem")

// amsthm's proof: italic run-in label, \topsep 6pt plus 6pt, and the QED
// box at the end of the last line (or where `#qedhere` is put).
#let proof-format(label) = (name, number, body, ..args) => context {
  let cfg = config.get()
  let adjust = cfg.normalsize.at(1) - top-skip
  theorem-start("proof", adjust)
  thm-qed-done.update(false)
  emph[#if name != none { name } else { label }.]
  h(0.5em)
  body
  context if thm-qed-done.at(here()) == false {
    h(1fr)
    thm-qed-show
  }
  end-mark
  theorem-end-mark
  theorem-end
  stretch-after("proof")
  indent-next
  v(theorem-skip-below("proof", adjust), weak: true)
}

/// Proof (\begin{proof}); `#proof[Proof of @thm:main][...]` changes the label.
#let proof = thmenv("proof", none, none, proof-format("Proof")).with(numbering: none, supplement: "Proof")
/// Solution (\begin{solution}): a proof labeled "Solution."
#let solution = thmenv("solution", none, none, proof-format("Solution")).with(numbering: none, supplement: "Solution")

/// Switches to appendix mode: section headings become "Appendix A: Title",
/// and equations, figures, and tables are numbered A.1, A.2, ...
/// Use as `#show: appendix`.
#let appendix(body) = {
  in-appendix.update(true)
  counter(heading).update(0)
  set heading(numbering: "A.1")
  body
}

// ---------------------------------------------------------------------------
// booktabs-style rules for tables. Use the rules as table children, and
// `booktabs-inset(..)` as the table's `inset` to get the spacing that
// booktabs puts around its rules (\aboverulesep, \belowrulesep).
// ---------------------------------------------------------------------------

#let toprule = table.hline(stroke: 0.08em)
#let midrule = table.hline(stroke: 0.05em)
#let bottomrule = table.hline(stroke: 0.08em)
#let cmidrule(start, end) = table.hline(start: start, end: end, stroke: 0.03em)

/// Cell inset for a table with booktabs rules. `above-rule` lists the rows
/// directly above a rule (they get \aboverulesep below), `below-rule` the rows
/// directly below a rule (they get \belowrulesep above).
#let booktabs-inset(above-rule: (), below-rule: (0,)) = (x, y) => (
  x: 6 * tpt,
  top: 8.4 * tpt - top-skip + if y in below-rule { 0.65 * 4.6 * tpt } else { 0pt },
  bottom: 3.6 * tpt + if y in above-rule { 0.4 * 4.6 * tpt } else { 0pt },
)

// ---------------------------------------------------------------------------
// Title block
// ---------------------------------------------------------------------------

// Affiliations (\affilblock / \affil): numbered with superscripts if there is
// more than one.
#let render-affiliations(affiliations) = {
  let affs = if type(affiliations) == array { affiliations } else { (affiliations,) }
  let numbered = affs.len() > 1
  for (i, a) in affs.enumerate() {
    block(above: 3 * tpt + 13 * tpt - top-skip, below: 0pt, {
      set par(leading: 13 * tpt - top-skip)
      if numbered { [#text(size: 7 * tpt, baseline: -3.6 * tpt, top-edge: 0pt, str(i + 1))#box(width: 2.65 * tpt)] }
      a
    })
  }
}

// Lines of a title element: font `sz` = (size, baselineskip).
#let title-lines(sz, body, weight: "regular", style: "normal") = {
  set text(size: sz.at(0), weight: weight, style: style, top-edge: top-skip, bottom-edge: "baseline")
  set par(leading: sz.at(1) - top-skip, spacing: sz.at(1) - top-skip)
  body
}

// A title element whose first baseline is `skip` below the previous baseline.
#let title-block(skip, body) = block(above: skip - top-skip, below: 0pt, width: 100%, body)

// \sptitle / \dochead: \LARGE bold above the type area. `dy` is the baseline
// relative to the top of the type area.
#let place-dochead(dochead, dy, right: 0pt) = place(top + left, dy: dy - top-skip,
  block(width: 100% - right, title-lines(LARGE, dochead, weight: "bold")))

#let make-title(style, title, dochead, authors, affiliations, abstract, keywords, page-one-footer, pubinfo, reviewer, cfg) = {
  // \pageonefooter: a footnote without a mark, attached to the last title element
  let page-one-note = if page-one-footer != none [#footnote(numbering: _ => "")[#page-one-footer] <coli-page-one-footer>]
  set par(first-line-indent: 0pt, justify: false)
  let ns = cfg.normalsize

  if style in ("article", "discussion") {
    // \dochead: above the type area (\vskip -52.5pt, \LARGE bold)
    if dochead != none {
      place-dochead(dochead, -(margin-top - 42.65 * tpt), right: if style == "discussion" { 4 * 12 * tpt } else { 0pt })
    }

    // \title: \Large bold; ragged right with 4pc right indent (discussion:
    // plain ragged right)
    // without \dochead the first title line sits at the top of the type area
    // (its height exceeds \topskip)
    block(above: 0pt, below: 0pt, inset: (right: if style == "discussion" { 0pt } else { 4 * 12 * tpt }), {
      v(if dochead != none { 34.0 * tpt } else { 11.51 * tpt } - top-skip)
      title-lines(Large, title, weight: "bold")
    })

    // authors: \large, 13pt baselineskip, 29pt below the title (whose last
    // line has the depth of a "y"); TeX's \lineskip rule applies when the
    // author line is tall (superscripts)
    if authors != none {
      let author-skip = context {
        // depth of "y" in the title font (URW Palladio, \Large bold)
        let title-depth = 3.35 * tpt
        // height of the author line: at least an "l" (\vphantom{pl}), more
        // with superscripts (affiliation numbers, footnote marks)
        let author-height = measure({
          set text(size: large.at(0), top-edge: "bounds", bottom-edge: "baseline")
          [pl]
        }).height
        let r = repr(authors)
        if r.contains("super(") or r.contains("footnote(") {
          author-height = calc.max(author-height, 4.36 * tpt + measure({
            set text(size: 8 * tpt, top-edge: "bounds", bottom-edge: "baseline")
            [1]
          }).height)
        }
        v(29 * tpt + calc.max(13 * tpt, title-depth + 1 * tpt + author-height) - top-skip)
      }
      author-skip
      block(above: 0pt, below: 0pt, {
        set text(size: large.at(0), top-edge: top-skip, bottom-edge: "baseline")
        set par(leading: large.at(1) - top-skip)
        set super(size: 8 * tpt, baseline: -4.36 * tpt, typographic: false)
        authors
      })
    }

    if affiliations == none and authors != none {
      // the author's \vspace{12pt}, then \addvspace{31pt}
      block(above: 0pt, below: 42.6 * tpt + ns.at(1) - top-skip, width: 100%)
    }
    if affiliations != none {
      block(above: 21.02 * tpt, below: 0pt, {
        set text(size: ns.at(0), top-edge: top-skip, bottom-edge: "baseline")
        render-affiliations(affiliations)
      })
    }
  } else if style == "bookreview" {
    // \sptitle at -52.5pt, title (12/12 bold) 42.5pt below it
    if dochead != none { place-dochead(dochead, -(margin-top - 42.65 * tpt) - 0.15 * tpt) }
    block(above: 0pt, below: 0pt, {
      if dochead != none { v(30.8 * tpt - top-skip) }
      title-lines((12 * tpt, 12 * tpt), title, weight: "bold")
    })
    // authors: \normalsize bold, 12pt below the title; each author is followed
    // by \vspace{12pt} and its affiliation block (an empty line if none)
    if authors != none {
      title-block(24 * tpt, title-lines(ns, authors, weight: "bold"))
      if affiliations != none {
        title-block(24 * tpt, title-lines(ns, render-affiliations(affiliations)))
      } else {
        title-block(24 * tpt, title-lines(ns, box(height: top-skip)))
      }
    }
    if pubinfo != none { title-block(24 * tpt, title-lines(ns, pubinfo)) }
    if reviewer != none { title-block(24 * tpt, title-lines(ns, style: "italic")[Reviewed by \ #reviewer]) }
    // \addvspace{12pt}
    block(above: 0pt, below: 24 * tpt - top-skip, width: 100%)
  } else if style == "brief" {
    // The title block of "Briefly Noted" spans both columns but is set in the
    // column width; it starts above the type area (\vskip -56.3pt).
    let col-width = (text-width - 24 * tpt) / 2
    let stack = block(width: col-width, {
      title-lines((10 * tpt, 11 * tpt), title, weight: "bold")
      if authors != none {
        title-block(16 * tpt, title-lines(small, authors, weight: "bold"))
        // \vspace{12pt} and the (empty) affiliation block
        if affiliations != none {
          title-block(22 * tpt, title-lines(small, render-affiliations(affiliations)))
        } else {
          title-block(22 * tpt, title-lines(small, box(height: top-skip)))
        }
      }
      if pubinfo != none { title-block(16 * tpt, title-lines(small, pubinfo)) }
    })
    // first title baseline 12.48pt above the type area
    let rise = 12.48 * tpt + top-skip
    place(top, scope: "parent", float: true, clearance: 40.25 * tpt - top-skip, context {
      let h = measure(stack).height
      block(width: 100%, height: h - rise, {
        if dochead != none { place-dochead(dochead, -(margin-top - 42.85 * tpt)) }
        move(dy: -rise, stack)
      })
    })
  } else if style == "pubrec" {
    if dochead != none { place-dochead(dochead, -(margin-top - 41.85 * tpt)) }
  }

  // \addvspace{31pt}, then the abstract in italics with 13pt baselineskip.
  if abstract != none {
    block(above: 40.2 * tpt - 0.72 * tpt - top-skip, below: 12 * tpt + ns.at(1) - top-skip, {
      set text(style: "italic", top-edge: top-skip, bottom-edge: "baseline")
      set par(leading: 13 * tpt - top-skip, spacing: 13 * tpt - top-skip, justify: true)
      abstract
      page-one-note
    })
  }
  if abstract == none and page-one-note != none { place(page-one-note) }
  if keywords != none {
    block(above: 12 * tpt + 12 * tpt - top-skip, below: 0pt, [Keywords: #keywords])
  }
}

// ---------------------------------------------------------------------------
// The main template function
// ---------------------------------------------------------------------------

/// Typesets a paper in the style of Computational Linguistics.
#let coli(
  /// Paper title. -> content
  title: none,
  /// Article type shown above the title (\dochead), e.g. "Long Paper",
  /// "Short Paper", "Survey", "Squibs and Discussions". -> content | none
  dochead: none,
  /// Author line, as content. Use `#super[1]` for affiliation marks and
  /// `#thanks[...]` for title footnotes. -> content
  authors: none,
  /// Affiliations: an array of content (numbered if more than one).
  affiliations: none,
  abstract: none,
  keywords: none,
  /// Running heads (\runningtitle, \runningauthor).
  running-title: none,
  running-author: none,
  /// Journal metadata (\jvol, \jnum, \jyear); authors need not change these.
  volume: "vv",
  number: "nn",
  year: 2025,
  /// Text at the bottom of page 1 (\pageonefooter), e.g. action editor and
  /// submission dates.
  page-one-footer: none,
  /// Replaces the copyright line at the bottom of page 1.
  copyright: none,
  /// Article type, after the class options of clv2025.cls:
  /// "article" (default), "discussion" (Squibs and Discussions),
  /// "bookreview" (Book Review), "brief" (Briefly Noted, two columns),
  /// "pubrec" (Publications Received, two columns).
  style: "article",
  /// Bibliographic information of the reviewed book (\pubinfo), for
  /// "bookreview" and "brief".
  pubinfo: none,
  /// The reviewer (\reviewer): shown as "Reviewed by" in a book review, and
  /// by `#endbody()` at the end of a "Briefly Noted" text.
  reviewer: none,
  /// The class option `index` has no effect in clv2025.cls; accepted for
  /// completeness.
  index: false,
  /// Double-spaced manuscript version (\documentclass[manuscript]).
  manuscript: false,
  /// Fill every completed page to the bottom line like LaTeX's \flushbottom,
  /// by stretching the space around headings, lists, displays and in-text
  /// floats. Set to false for ragged-bottom pages.
  flushbottom: true,
  /// How flush-bottom pages distribute their extra space.
  /// "balanced": the space between paragraphs stretches too, as with
  /// \parskip `0pt plus 1pt` (half as willing as the skips around headings,
  /// displays, lists, ..., which have plus 2pt).
  /// "clv2025": exactly the glue of clv2025.cls, whose \parskip is rigid, so
  /// that all extra space goes around displays, headings and lists, as in the
  /// official LaTeX template. -> str
  page-stretch: "balanced",
  body,
) = {
  set document(title: title)
  let cfg = style-config(style)
  config.update(cfg)
  reviewer-state.update(reviewer)
  let normalsize = cfg.normalsize
  let par-indent = cfg.par-indent
  let bskip = if manuscript { 2 * normalsize.at(1) } else { normalsize.at(1) }
  display-bskip.update(bskip)
  // distance between the last line of a paragraph and the next line (plus \parskip)
  let par-gap = bskip - top-skip + cfg.parskip
  assert(page-stretch in ("balanced", "clv2025"),
    message: "page-stretch must be \"balanced\" or \"clv2025\", not " + repr(page-stretch))
  // the stretch of \parskip
  let parskip-stretch = if page-stretch == "balanced" { 1 * tpt } else { 0pt }

  set page(
    width: page-width,
    height: page-height,
    margin: (
      left: margin-left,
      right: page-width - margin-left - text-width,
      top: margin-top,
      bottom: page-height - margin-top - text-height,
    ),
    columns: cfg.columns,
    header: make-header(style, dochead, running-title, running-author, volume, number),
    header-ascent: head-sep,
    footer: make-footer(style, year, copyright, normalsize),
    footer-descent: foot-skip - top-skip,
  )

  set text(font: cl-serif, size: normalsize.at(0), top-edge: top-skip, bottom-edge: "baseline",
    lang: "en", hyphenate: true, costs: (hyphenation: 300%))
  set columns(gutter: 24 * tpt)  // (also `gutter` below)
  set par(justify: true, leading: bskip - top-skip, spacing: par-gap,
    first-line-indent: (amount: par-indent, all: false))
  show math.equation: set text(font: cl-math)
  show raw: set text(font: cl-mono, size: normalsize.at(0))
  show link: it => it

  // ----- headings -----
  set heading(numbering: "1.1")
  // A head directly after another (no text in between) sets LaTeX's
  // \if@nobreak, and \@startsection then adds no skip of its own: the
  // afterskip of the previous head (12pt) is the whole gap, without stretch.
  // A display head marks its end and every paragraph marks its end; a head
  // follows another directly if no paragraph, display or figure ends in
  // between. (This depends on the order of the document only, not on
  // positions, so it does not disturb convergence.)
  let heading-end = [#metadata("coli-heading-end")<coli-heading-end>]
  let par-end = [#metadata("coli-par-end")<coli-par-end>]
  let ends-marked(body) = {
    // the last leaf of the paragraph body (sequences may be nested)
    let last = body
    while last.fields().at("children", default: ()).len() > 0 { last = last.children.last() }
    last.func() == metadata and last.value == "coli-par-end"
  }
  // Stretch between two paragraphs (\parskip) on flush-bottom pages. Only
  // between two paragraphs of the main flow that directly follow each other:
  // no heading, display, list, figure, theorem or other element with
  // spacing of its own lies between them (in LaTeX, these have glue of their
  // own instead of \parskip, or the text after them continues the
  // paragraph). Typst indents a paragraph only when it directly follows
  // another one, so a paragraph that is not indented gets no stretch either
  // (e.g. after a block of another template or of the document). Only where
  // both paragraphs lie in the same column, so that the stretch never ends
  // up at the bottom of a column. Not inside blocks, cells, footnotes and
  // the like (see `nested-flag`), where fractional spacing would expand the
  // block. The natural size stays the paragraph spacing.
  // (Whether a paragraph is in the main flow is recorded at its start.)
  let par-start = context [#metadata(outline.indent not in (nested-flag, procrustes-nested-flag))<coli-par-start>]
  let par-weight = parskip-stretch / 1pt
  let interrupting = selector.or(heading, <coli-heading-end>, math.equation.where(block: true),
    figure.where(placement: none), figure.where(kind: "thmenv"), <coli-thm-end>, <procrustes-end>,
    list, enum, terms, table, raw.where(block: true), quote.where(block: true))
  let gutter = 24 * tpt
  let column-width = (text-width - (cfg.columns - 1) * gutter) / cfg.columns
  let column-of(p) = calc.clamp(int((p.x - margin-left + gutter / 2) / (column-width + gutter)), 0, cfg.columns - 1)
  let indented(p) = {
    let indent = par.first-line-indent
    let amount = if type(indent) == dictionary { indent.amount } else { indent }
    let x = p.x - margin-left - column-of(p) * (column-width + gutter)
    amount.to-absolute() > 0pt and calc.abs((x - amount.to-absolute()) / 1pt) < 0.5
  }
  let par-stretch = context {
    if par-weight > 0 and flush-enabled.get() and outline.indent not in (nested-flag, procrustes-nested-flag) {
      let previous = query(selector(<coli-par-end>).before(here()))
      // (The previous paragraph must be one of the main flow too, not, e.g.,
      // one in the title block or in a list.)
      let previous-start = query(selector(<coli-par-start>).before(here()))
      let start = query(selector(<coli-par-start>).after(here()))
      let end = query(selector(<coli-par-end>).after(here()))
      if previous.len() > 0 and previous-start.len() > 0 and previous-start.last().value == true and start.len() > 0 and end.len() > 0 {
        let (a, b) = (previous.last().location().position(), start.first().location().position())
        if a.page == b.page and column-of(a) == column-of(b) and b.y > a.y and indented(b) and query(interrupting
            .after(previous.last().location()).before(end.first().location())).len() == 0 {
          // A weak fractional space swallows the weak paragraph spacing, so
          // that is restored first.
          v(par.spacing)
          v(par-weight * 1fr, weak: true)
        }
      }
    }
  }
  // (Only when paragraphs stretch, so that "clv2025" leaves everything as
  // it was.)
  show block: it => if par-weight > 0 { set outline(indent: nested-flag); it } else { it }
  show grid.cell: it => if par-weight > 0 { set outline(indent: nested-flag); it } else { it }
  show table.cell: it => if par-weight > 0 { set outline(indent: nested-flag); it } else { it }
  show footnote.entry: it => if par-weight > 0 { set outline(indent: nested-flag); it } else { it }
  show par: it => if ends-marked(it.body) { it } else {
    let fields = it.fields()
    let body = fields.remove("body")
    let original-label = fields.remove("label", default: none)
    if par-weight > 0 { par-stretch; [#par(..fields, par-start + body + par-end)#original-label] } else {
      [#par(..fields, body + par-end)#original-label]
    }
  }
  let follows-heading() = {
    let prev = query(selector(<coli-heading-end>).before(here()))
    if prev.len() == 0 { return false }
    let material = selector.or(<coli-par-end>, figure, math.equation.where(block: true))
    query(material.after(prev.last().location()).before(here())).len() == 0
  }
  // A head (section): bold, "1. Title", 12pt above and below.
  show heading.where(level: 1): it => context {
    let app = in-appendix.get()
    if app {
      counter(math.equation).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
    }
    // The first section follows the abstract's \addvspace{12pt}, which
    // swallows the (equal) stretchable section skip in LaTeX.
    if not (counter(heading).get() == (1,) and not app) and not follows-heading() { stretch-before("heading", adjust: par-gap) }
    block(above: natural("heading") + par-gap, below: natural("heading", side: "below") + par-gap, sticky: true, {
      set par(first-line-indent: 0pt, justify: false, hanging-indent: 0pt)
      set text(size: normalsize.at(0), weight: "bold")
      if it.numbering != none and app {
        [Appendix #counter(heading).display("A"): #it.body]
      } else if it.numbering != none {
        [#counter(heading).display("1.")#h(0.25em, weak: false)#it.body]
      } else {
        it.body
      }
    })
    heading-end
  }
  // B head (subsection): bold, "1.1 Title", 12pt above and below.
  show heading.where(level: 2): it => context {
    if not follows-heading() { stretch-before("heading", adjust: par-gap) }
    block(above: natural("heading") + par-gap, below: natural("heading", side: "below") + par-gap, sticky: true, {
      set par(first-line-indent: 0pt, justify: false)
      set text(size: normalsize.at(0), weight: "bold")
      if it.numbering != none [#counter(heading).display()#h(0.25em)#it.body] else { it.body }
    })
    heading-end
  }
  // C head (subsubsection): bold run-in "1.1.1 Title." Write the paragraph
  // directly below the heading (no blank line) to get a run-in heading.
  show heading.where(level: 3): it => {
    context if follows-heading() {
      // \if@nobreak: \vskip-12pt takes back most of the head's afterskip.
      v(-12 * tpt)
      flush-separator
    } else {
      run-in-start("heading", adjust: par-gap)
    }
    text(weight: "bold", {
      if it.numbering != none [#counter(heading).display()#h(0.25em)]
      it.body
      [.]
    })
  }
  // D head (paragraph): italic run-in, unnumbered.
  show heading.where(level: 4): it => {
    context if follows-heading() {
      // the afterskip of the head before
      v(natural("heading", side: "below") + par-gap, weak: true)
      flush-separator
    } else {
      run-in-start("heading", adjust: par-gap)
    }
    text(style: "italic", weight: "regular", [#it.body.])
  }
  // E head (subparagraph): upright run-in "Title.", indented by \parindent,
  // 6pt plus 2pt above and 1em after the period.
  show heading.where(level: 5): it => {
    context if follows-heading() {
      // the afterskip of the head before
      v(natural("heading", side: "below") + par-gap, weak: true)
      flush-separator
    } else {
      run-in-start("subparagraph", adjust: par-gap)
    }
    h(par-indent)
    text(weight: "regular", [#it.body.])
    h(1em)
  }

  // ----- lists -----
  show list: show-list
  show enum: show-enum
  set terms(indent: 0pt, hanging-indent: 18 * tpt, separator: h(0.5em))
  show terms.item: it => block(above: 6 * tpt + par-gap, below: 6 * tpt + par-gap)[*#it.term:* #it.description]

  // ----- equations -----
  set math.equation(numbering: n => context {
    if in-appendix.get() { numbering("(A.1)", counter(heading).get().first(), n) } else { numbering("(1)", n) }
  })
  show math.equation.where(block: true): set block(above: 0pt, below: 0pt)
  // rows of multi-line displays: \jot = 6pt, plus \lineskip for tall rows
  show math.equation.where(block: true): set par(leading: 8.6 * tpt)
  show math.equation.where(block: true): it => display-math(it)

  // ----- figures and tables -----
  let fig-numbering = n => context {
    if in-appendix.get() { numbering("A.1", counter(heading).get().first(), n) } else { numbering("1", n) }
  }
  set figure(numbering: fig-numbering, placement: auto, gap: 5.5 * tpt)
  set figure(supplement: it => if it.func() == table { [Table] } else { [Figure] })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: it => context {
    set par(first-line-indent: 0pt, justify: false, hanging-indent: 0pt)
    set text(hyphenate: false)  // \raggedright: TeX hardly ever hyphenates
    set align(left)
    fontsize(small, {
      text(weight: "bold")[#it.supplement~#it.counter.display(it.numbering)]
      linebreak()
      it.body
    })
  }
  show figure: it => {
    // theorem environments (ctheorems) are figures of kind "thmenv"
    // Typst centres the content of figures; the theorem body is set like
    // the text around it.
    if it.kind == "thmenv" { return { set align(left); it.body } }
    set align(left)
    // The caption goes where figure.caption(position: ..) says: tables
    // default to top (CL style, set above), everything else to bottom.
    let cap-pos = if it.caption == none { none } else if it.caption.has("position") { it.caption.position } else { figure.caption.position }
    let cap-below = cap-pos == bottom
    // \intextsep 12pt (+ the depth of the line above), \vskip-2.6pt after the caption
    let content = block(width: 100%, above: 14.7 * tpt, below: 14.1 * tpt, breakable: false, {
      if it.caption != none and not cap-below { it.caption; v(2.5 * tpt + small.at(1) - top-skip - 3.9 * tpt) }
      if it.kind == table { it.body } else { align(center, it.body) }
      if cap-below { v(it.gap + small.at(1) - top-skip); it.caption }
    })
    if it.placement == none {
      // \intextsep is added with \vskip, i.e. on top of the skip before it
      // (paragraph spacing or a heading's afterskip), except at a page top.
      context if not at-top() { flush-separator }
      stretch-before("figure", adjust: 2.7 * tpt - par-gap)
      no-flush(block(above: natural("figure") + 2.7 * tpt - par-gap,
        below: natural("figure", side: "below") + 2.1 * tpt, { content; end-mark }))
      stretch-after("figure")
    } else {
      place(it.placement, float: true, scope: it.scope, clearance: 30 * tpt, no-flush(content))
    }
  }
    // tabular rows: \arraystretch 1 => strut 8.4pt above and 3.6pt below the baseline
  set table(stroke: none, inset: (x: 6 * tpt, top: 8.4 * tpt - top-skip, bottom: 3.6 * tpt))

  // ----- footnotes -----
  set footnote.entry(
    separator: line(length: 15 * 12 * tpt, stroke: 0.5 * tpt),
    clearance: 23 * tpt - 6.65 * tpt,
    gap: 9.33 * tpt - 6.65 * tpt,
    indent: 0pt,
  )
  show footnote.entry: it => no-flush({
    set text(size: footnotesize.at(0), top-edge: 6.65 * tpt, bottom-edge: "baseline")
    set par(leading: footnotesize.at(1) - 6.65 * tpt, spacing: footnotesize.at(1) - 6.65 * tpt,
      justify: false, first-line-indent: (amount: 8 * tpt, all: false), hanging-indent: 0pt)
    // displayed equations in footnotes: \abovedisplayskip = 9pt in \footnotesize
    show math.equation.where(block: true): it => display-math(it, skip: 9 * tpt, bskip: 9 * tpt, line-top: 6.65 * tpt, stretch: false)
    if it.note.has("label") and it.note.label == <coli-page-one-footer> {
      v(footnotesize.at(1), weak: false)
      it.note.body
    } else {
      let loc = it.note.location()
      let num = numbering(it.note.numbering, ..counter(footnote).at(loc))
      pad(left: 12 * tpt, {
        place(top + left, dx: -12 * tpt, box(width: 8 * tpt, align(right, num)))
        it.note.body
      })
    }
  })

  // ----- theorems -----
  // (like ctheorems' thmrules, except for the equation rule: display math is
  // handled by `display-math`)
  thm-qed-symbol.update(qed-symbol)
  show metadata.where(value: "thm-qedhere"): {
    h(1fr)
    thm-qed-show
  }
  show ref: it => {
    let el = it.element
    if el == none or el.func() != figure or el.kind != "thmenv" { return it }
    let supplement = if it.citation.supplement != none { it.citation.supplement } else { el.supplement }
    let thms = query(selector(<meta:thmenvcounter>).after(el.location()))
    let number = thmcounters.at(thms.first().location()).at("latest")
    link(it.target, [#supplement~#numbering(el.numbering, ..number)])
  }

  // ----- citations and bibliography -----
  show: cl-refsection

  // ----- title -----
  make-title(style, title, dochead, authors, affiliations, abstract, keywords, page-one-footer, pubinfo, reviewer, cfg)
  // \maketitle resets the footnote counter
  counter(footnote).update(0)

  // The glue of clv2025.cls, which procrustes stretches on flush-bottom pages.
  // The template adds the TeX-to-Typst baseline corrections to the natural
  // sizes (`adjust`). clv2025 has no active shrink ("minus") in these skips.
  let ec = cfg.extract
  show: flush-bottom.with(enabled: flushbottom, stretch: (
    // \section ... \paragraph: beforeskip -12pt plus -2pt (the minus sign
    // only means "do not indent the next paragraph"), afterskip 12pt
    // A heading starts a paragraph, so \parskip comes on top of the skip
    // above it (see `page-stretch`).
    heading: (above: glue(12 * tpt, plus: 2 * tpt + parskip-stretch), below: 12 * tpt),
    subparagraph: glue(6 * tpt, plus: 2 * tpt + parskip-stretch),
    acknowledgments: glue(14 * tpt, plus: 2 * tpt + parskip-stretch),
    display: glue(cfg.display-skip, plus: 2 * tpt),  // \abovedisplayskip
    list: glue(cfg.list.topsep, plus: 2 * tpt),      // \topsep
    extract: (above: glue(ec.above, plus: 2 * tpt), below: glue(ec.below, plus: 2 * tpt)),
    displaytext: (above: glue(14 * tpt, plus: 2 * tpt), below: glue(12 * tpt, plus: 2 * tpt)),
    algorithm: glue(12 * tpt, plus: 2 * tpt),
    theorem: glue(6 * tpt, plus: 2 * tpt),           // \topsep of the break style
    proof: glue(6 * tpt, plus: 6 * tpt),             // amsthm's \topsep
    figure: glue(12 * tpt, plus: 2 * tpt),           // \intextsep
  ))
  body
}
