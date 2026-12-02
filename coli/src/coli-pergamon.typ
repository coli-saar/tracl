// Pergamon (0.8.0) configuration that reproduces the output of compling.bst
// (Computational Linguistics, natbib author-year) for citations and for the
// reference list.
//
// Usage:
//   #import "coli-pergamon.typ": *
//   #add-cl-bib-resource(read("refs.bib"))      // sentence-cases titles like BibTeX
//   #show: cl-refsection                        // citations + `@key` syntax
//   ... #citep("woods") #citet("woods") @woods ...
//   #print-cl-bibliography()                    // or show-all: true  (= \nocite{*})

#import "@preview/pergamon:0.8.0": *
#import "@preview/procrustes:0.1.0": glue, stretch-before, no-flush
#import "@preview/oxifmt:1.0.0": strfmt

#let nb = "\u{a0}"

// ---------------------------------------------------------------------------
// Sentence casing of titles (BibTeX change.case$ "t") on the raw .bib source.
// Pergamon/citegeist strip the braces from titles when loading, so the case
// change has to happen before the bib string is handed to add-bib-resource.
// ---------------------------------------------------------------------------

// BibTeX change.case$ "t" on a string with {brace protection}: everything at
// brace depth 0 is lowercased, except the first character and the first
// character after a colon+whitespace.
#let bibtex-title-case(s) = {
  let out = ""
  let depth = 0
  let prev = none
  let prev-colon = false
  for (i, c) in s.clusters().enumerate() {
    if c == "{" {
      depth += 1
      out += c
      prev-colon = false
    } else if c == "}" {
      depth -= 1
      out += c
      prev-colon = false
    } else if depth == 0 {
      let is-space = c.match(regex("^\s$")) != none
      if i == 0 or (prev-colon and prev != none and prev.match(regex("^\s$")) != none) {
        out += c
      } else {
        out += lower(c)
      }
      if c == ":" { prev-colon = true } else if not is-space { prev-colon = false }
    } else {
      out += c
    }
    prev = c
  }
  out
}

// Finds the value of field `name` in an entry body and returns
// (start, end, inner-text) as byte offsets of the value including delimiters,
// or none.
#let find-field-value(body, name) = {
  let m = body.match(regex("(?i)(^|[\s,])" + name + "\s*=\s*"))
  if m == none { return none }
  let rest = body.slice(m.end)
  let first = rest.first()
  if first != "{" and first != "\"" { return none }
  let depth = 0
  let k = 0
  let end = none
  for c in rest.clusters() {
    if c == "{" { depth += 1 }
    else if c == "}" { depth -= 1 }
    if first == "{" and depth == 0 { end = k + c.len(); break }
    if first == "\"" and c == "\"" and depth == 0 and k > 0 { end = k + c.len(); break }
    k += c.len()
  }
  if end == none { return none }
  (m.end, m.end + end, rest.slice(1, end - 1))
}

#let title-cased-types = (
  "article", "inproceedings", "conference", "incollection", "techreport",
  "mastersthesis", "misc", "unpublished", "booklet",
)

/// Applies BibTeX's sentence-casing (as compling.bst does for the titles of
/// articles, papers, reports, ...) to the `title` fields of a bibtex string.
/// Book titles (book, inbook, phdthesis, proceedings, manual) are left alone,
/// just like in the bst file. `{Brace-protected}` text is preserved.
#let cl-sentence-case-bibtex(src) = {
  let entries = src.matches(regex("@(\w+)\s*[\{\(]"))
  if entries.len() == 0 { return src }
  let out = src.slice(0, entries.first().start)
  for (i, e) in entries.enumerate() {
    let stop = if i + 1 < entries.len() { entries.at(i + 1).start } else { src.len() }
    let kind = lower(e.captures.first())
    let chunk = src.slice(e.start, stop)
    if kind not in ("string", "comment", "preamble") {
      let hdr0 = e.end - e.start
      let comma = chunk.slice(hdr0).position(",")
      if comma != none {
        let has-name = chunk.contains(regex("(?i)(^|[\s,])(author|editor)\s*="))
        let extra = ""
        if not has-name {
          // bst: label from `key`, else the first three characters of the cite key
          let km = chunk.match(regex("(?i)(^|[\s,])key\s*=\s*[\{\"]([^\}\"]*)"))
          let lab = if km != none { km.captures.at(1) } else { let ck = chunk.slice(hdr0, hdr0 + comma).trim().clusters(); ck.slice(0, calc.min(3, ck.len())).join() }
          extra = " shortauthor = {{" + lab + "}},"
        }
        chunk = chunk.slice(0, hdr0 + comma + 1) + " clorder = {" + str(1000000 + i) + "}," + extra + chunk.slice(hdr0 + comma + 1)
      }
    }
    let fields = ()
    if kind in title-cased-types { fields.push("title") }
    if kind in ("mastersthesis", "phdthesis") { fields.push("type") }
    for f in fields {
      let hdr = e.end - e.start
      let body = chunk.slice(hdr)
      let v = find-field-value(body, f)
      if v != none {
        let cased = bibtex-title-case(v.at(2))
        chunk = chunk.slice(0, hdr + v.at(0)) + "{" + cased + "}" + chunk.slice(hdr + v.at(1))
      }
    }
    out += chunk
  }
  out
}

/// Like `add-bib-resource`, but (by default) sentence-cases titles the way
/// compling.bst does. Pass `sentence-case: false` for verbatim titles.
#let add-cl-bib-resource(bibtex-string, sentence-case: true, ..args) = {
  let src = if sentence-case { cl-sentence-case-bibtex(bibtex-string) } else { bibtex-string }
  add-bib-resource(src, ..args)
}

// ---------------------------------------------------------------------------
// Small TeX -> Typst helpers
// ---------------------------------------------------------------------------

#let clean-tex(s) = {
  s.replace("'", "’").replace("---", "—").replace("--", "–").replace("``", "“").replace("''", "”")
   .replace("{", "").replace("}", "")
}

#let render-tex(s) = {
  let m = s.match(regex("\\\\(?:emph|textit|textsl)\{"))
  if m == none { return clean-tex(s) }
  let pre = s.slice(0, m.start)
  let rest = s.slice(m.end)
  let depth = 1
  let k = 0
  for c in rest.clusters() {
    if c == "{" { depth += 1 }
    else if c == "}" { depth -= 1; if depth == 0 { break } }
    k += c.len()
  }
  [#clean-tex(pre)#emph(render-tex(rest.slice(0, k)))#render-tex(rest.slice(calc.min(k + 1, rest.len())))]
}

// Converts a (La)TeX-ish bib field value to content.
#let tex(s) = {
  if s == none { return none }
  let s = s.replace(regex("\s+"), " ").trim()
  if s == "" { return none }
  s = s.replace("\\ ", " ").replace("\\&", "&").replace("\\%", "%").replace("~", nb)
  render-tex(s)
}

#let upper-first(s) = if s.len() == 0 { s } else { upper(s.first()) + s.slice(s.first().len()) }

// ---------------------------------------------------------------------------
// Field access
// ---------------------------------------------------------------------------

#let fld(reference, ..names) = {
  for n in names.pos() {
    let v = reference.fields.at(n, default: none)
    if v != none and type(v) == str {
      let v = v.replace(regex("\s+"), " ").trim()
      if v != "" { return v }
    }
  }
  none
}

#let tfld(reference, ..names) = tex(fld(reference, ..names))

// tie.or.space.prefix: "~" if the string is shorter than 3 characters
#let tie-or-space(s) = if s.clusters().len() < 3 { nb } else { " " }

// ---------------------------------------------------------------------------
// Names (format.names / format.names.ed / format.lab.names)
// ---------------------------------------------------------------------------

#let is-others(n) = n.family == "others"

// first names; tie before the last token, like BibTeX's {ff~}
#let tie-given(given) = {
  let toks = given.split(" ").filter(t => t != "")
  if toks.len() <= 1 { return given }
  toks.slice(0, -1).join(" ") + nb + toks.last()
}

#let von-last(n) = {
  let pre = n.at("prefix", default: "")
  if pre == "" { n.family } else { pre + tie-or-space(pre) + n.family }
}

#let format-one-name(n, inverted: false) = {
  let giv = n.given
  let jr = n.at("suffix", default: "")
  if inverted {
    von-last(n) + (if giv != "" { ", " + tie-given(giv) } else { "" }) + (if jr != "" { ", " + jr } else { "" })
  } else {
    (if giv != "" { tie-given(giv) + tie-or-space(giv) } else { "" }) + von-last(n) + (if jr != "" { ", " + jr } else { "" })
  }
}

// `first-inverted`: "Family, Given" for the first name (bibliography authors);
// editors inside a title block use "Given Family" throughout.
#let format-names(names, first-inverted: true) = {
  let etal = is-others(names.last())
  let real = if etal { names.slice(0, -1) } else { names }
  let strs = real.enumerate().map(((i, n)) => format-one-name(n, inverted: first-inverted and i == 0))
  if etal {
    strs.join(", ") + (if names.len() > 2 { "," } else { "" }) + " et" + nb + "al."
  } else if strs.len() == 1 {
    strs.first()
  } else if strs.len() == 2 {
    strs.at(0) + " and " + strs.at(1)
  } else {
    strs.join(", ", last: ", and ")
  }
}

// citation label names: 1 -> A; 2 -> A and B; 3 -> A, B, and C; 4+ -> A et al.
#let label-names(names) = {
  let last-name(n) = von-last(n)
  let n = names.len()
  let etal = " et" + nb + "al."
  if n == 1 {
    last-name(names.first())
  } else if n == 2 {
    if is-others(names.at(1)) { last-name(names.first()) + etal }
    else { last-name(names.at(0)) + " and " + last-name(names.at(1)) }
  } else if n == 3 {
    if is-others(names.at(2)) { last-name(names.at(0)) + ", " + last-name(names.at(1)) + etal }
    else { names.map(last-name).join(", ", last: ", and ") }
  } else {
    last-name(names.first()) + etal
  }
}

// ---------------------------------------------------------------------------
// Citation style
// ---------------------------------------------------------------------------

#let cl-label-generator(index, reference) = {
  let authors-str = label-names(reference.fields.labelname)
  let pd = reference.fields.parsed-date
  let year = if pd != none and "year" in pd { str(pd.year) } else { "n.d." }
  let extradate = if "extradate" in reference.fields {
    numbering("a", reference.fields.extradate + 1)
  } else {
    none
  }
  let repr-str = authors-str + " " + year + if extradate == none { "" } else { extradate }
  ((authors-str, year, extradate), repr-str)
}

// natbib-style citation list: consecutive citations with the same authors are
// merged ("Surname 2024, 2025a"), and the years of consecutive citations with
// the same authors and year are compressed ("Surname 2025b,c,d").
#let cl-format-citation(reference-dicts, form, options) = {
  let prefix = options.at("prefix", default: none)
  let suffix = options.at("suffix", default: none)
  let paren = form == "p" or form == auto

  // group consecutive citations by author string
  let groups = ()
  for entry in reference-dicts {
    if type(entry) == str {
      groups.push((author: none, entries: (entry,)))
    } else {
      let (lbl, reference) = entry
      let (authors-str, year, extradate) = reference.reference.at("label")
      let key = repr(authors-str)
      if groups.len() > 0 and groups.last().author == key {
        groups.last().entries.push((lbl: lbl, authors: authors-str, year: year, extra: extradate))
      } else {
        groups.push((author: key, entries: ((lbl: lbl, authors: authors-str, year: year, extra: extradate),)))
      }
    }
  }

  let years(entries) = {
    let out = ()
    let prev-year = none
    for e in entries {
      let ed = if e.extra == none { "" } else { e.extra }
      if prev-year == e.year and e.extra != none and out.len() > 0 {
        out.push(link(label(e.lbl), [,#ed]))
      } else {
        if out.len() > 0 { out.push([, ]) }
        out.push(link(label(e.lbl), [#e.year#ed]))
      }
      prev-year = e.year
    }
    out.join()
  }

  let formatted = groups.map(g => {
    if g.author == none { return [*?#g.entries.first()?*] }
    let authors = g.entries.first().authors
    let lnk(body) = if g.entries.len() == 1 { link(label(g.entries.first().lbl), body) } else { body }
    if form == "name" { lnk(authors) }
    else if form == "year" { years(g.entries) }
    else if form == "t" { [#lnk(authors) (#years(g.entries))] }
    else if form == "g" { [#lnk(authors)'s (#years(g.entries))] }
    else { [#lnk(authors) #years(g.entries)] }
  })

  let body = formatted.join("; ")
  if prefix != none { body = [#prefix #body] }
  if suffix != none { body = [#body, #suffix] }
  if paren [(#body)] else { body }
}

/// The citation style: dictionary with `format-citation`, `label-generator`
/// and `reference-label` (see Pergamon's format-citation-authoryear).
#let cl-cite-style = {
  let base = format-citation-authoryear(
    author-year-separator: " ",
    citation-separator: "; ",
    prefix-separator: " ",
    suffix-separator: ", ",
    merge-separator: ", ",
  )
  base + ("label-generator": cl-label-generator, "format-citation": cl-format-citation)
}

/// Makes `@key` and `@key[page 15]` produce a parenthetical citation if `key`
/// is not a regular Typst label.
#let cl-ref-rule(it) = context {
  if query(it.target).len() > 0 {
    it
  } else {
    let sup = if it.supplement == auto or it.supplement == none { none } else { it.supplement }
    if sup == none { cite(str(it.target)) } else { cite(str(it.target), suffix: sup) }
  }
}

/// Refsection with the Computational Linguistics citation style. Use as
/// `#show: cl-refsection` or `#cl-refsection[...]`.
#let cl-refsection(doc, ..args) = refsection(
  format-citation: cl-cite-style.format-citation,
  ..args,
  {
    show ref: cl-ref-rule
    doc
  }
)

// ---------------------------------------------------------------------------
// Reference list formatting (the bst entry types)
// ---------------------------------------------------------------------------

#let join-blocks(..xs) = {
  let parts = xs.pos().filter(x => x != none)
  let out = ()
  for (i, p) in parts.enumerate() {
    out.push(p)
    if i < parts.len() - 1 {
      let plain = if type(p) == str { p } else { content-to-string(p) }
      let last = if plain == none or plain.len() == 0 { "" } else { plain.last() }
      out.push(if last in (".", "?", "!") { " " } else { ". " })
    }
  }
  if out.len() == 0 { none } else { out.join() }
}

// all blocks, closed with a period (fin.entry)
#let entry(..xs) = {
  let body = join-blocks(..xs)
  let plain = if type(body) == str { body } else { content-to-string(body) }
  let last = if plain == none or plain.len() == 0 { "" } else { plain.last() }
  if last in (".", "?", "!") { body } else { [#body.] }
}

#let units(..xs) = {
  let parts = xs.pos().filter(x => x != none)
  if parts.len() == 0 { none } else { parts.join(", ") }
}

#let year-str(reference) = {
  let y = fld(reference, "year")
  if y == none {
    let pd = reference.fields.at("parsed-date", default: none)
    if pd != none and "year" in pd { y = str(pd.year) }
  }
  if y == none { return none }
  let extra = reference.fields.at("extradate", default: none)
  if extra != none { y + numbering("a", extra + 1) } else { y }
}

#let format-pages(p) = {
  if p == none { return none }
  let multi = p.contains(regex("[-–—,+]"))
  let dashed = p.replace(regex("[-–—]+"), "–")
  if multi { "pages" + tie-or-space(dashed) + dashed } else { "page" + tie-or-space(p) + p }
}

#let format-edition(reference) = {
  let e = fld(reference, "edition")
  if e == none { none } else { tex(lower(e) + " edition") }
}

#let format-bvolume(reference) = {
  let v = fld(reference, "volume")
  if v == none { return none }
  let s = fld(reference, "series")
  [volume#tie-or-space(v)#v#if s != none [ of #emph(tex(s))]]
}

#let format-number-series(reference, capitalize: false) = {
  if fld(reference, "volume") != none { return none }
  let n = fld(reference, "number")
  let s = fld(reference, "series")
  if n == none { tex(s) }
  else if s == none { tex(n) }
  else { [#if capitalize [Number] else [number]#tie-or-space(n)#n in #tex(s)] }
}

#let org-or-pub(first, address) = {
  if first == none and address == none { none }
  else if first == none { tex(address) }
  else if address == none { tex(first) }
  else { [#tex(first), #tex(address)] }
}

#let format-publisher-address(reference) = org-or-pub(fld(reference, "publisher"), fld(reference, "address", "location"))

#let format-note(reference) = {
  let n = fld(reference, "note")
  if n == none { none } else { tex(if n.starts-with("{") { n } else { upper-first(n) }) }
}

#let format-chapter(reference) = {
  let c = fld(reference, "chapter")
  if c == none { return none }
  let t = fld(reference, "type", "cl-type")
  let word = if t == none { "chapter" } else { lower(t) }
  [#word#tie-or-space(c)#c]
}

#let authors-block(reference) = {
  let a = reference.fields.at("parsed-author", default: none)
  if a == none { none } else { format-names(a) }
}

#let editors-block(reference, inverted: true) = {
  let e = reference.fields.at("parsed-editor", default: none)
  if e == none { none } else {
    [#format-names(e, first-inverted: inverted), #if e.len() > 1 [editors] else [editor]]
  }
}

#let entry-aliases = (
  "conference": "inproceedings", "mvproceedings": "proceedings",
  "mvbook": "book", "collection": "book", "mvcollection": "book",
  "reference": "book", "mvreference": "book",
  "bookinbook": "inbook", "suppbook": "inbook",
  "suppcollection": "incollection", "inreference": "incollection",
  "review": "article", "suppperiodical": "article",
  "thesis": "phdthesis", "report": "techreport",
)

#let cl-driver(reference, options) = {
  let kind0 = lower(reference.fields.at("cl-entry", default: reference.entry_type))
  let kind = entry-aliases.at(kind0, default: kind0)
  let yr = year-str(reference)
  let au = authors-block(reference)
  let note = format-note(reference)
  let title-plain = tfld(reference, "title")
  let title-emph = if title-plain == none { none } else { emph(title-plain) }
  let typ = fld(reference, "cl-type", "type")

  if kind == "article" {
    let jr = tfld(reference, "journal", "journaltitle")
    let vol = fld(reference, "volume")
    let num = fld(reference, "number")
    let pg = fld(reference, "pages")
    let volnumpages = {
      let vn = if vol == none and num == none { none } else { (if vol == none { "" } else { vol }) + (if num == none { "" } else { "(" + num + ")" }) }
      if pg == none { vn }
      else if vn == none { format-pages(pg) }
      else { vn + ":" + pg.replace(regex("[-–—]+"), "–") }
    }
    entry(au, yr, title-plain, units(if jr == none { none } else { emph(jr) }, volnumpages), note)
  } else if kind == "book" or kind == "inbook" {
    let head = if au != none { au } else { editors-block(reference) }
    if kind == "book" {
      entry(head, yr,
        units(title-emph, format-edition(reference), format-bvolume(reference)),
        format-number-series(reference, capitalize: true),
        format-publisher-address(reference), note)
    } else {
      entry(head, yr,
        units(title-emph, format-edition(reference), format-bvolume(reference),
          format-number-series(reference), format-chapter(reference)),
        format-publisher-address(reference), note)
    }
  } else if kind == "booklet" {
    entry(au, yr, title-plain,
      units(tfld(reference, "howpublished"), tfld(reference, "address", "location")), note)
  } else if kind == "incollection" {
    let ed = reference.fields.at("parsed-editor", default: none)
    let bt = tfld(reference, "booktitle")
    let in-part = [In #if ed != none [#format-names(ed, first-inverted: false), #if ed.len() > 1 [editors] else [editor], ]#if bt != none { emph(bt) }]
    let g1 = units(in-part, format-edition(reference), format-bvolume(reference), format-number-series(reference))
    let pa = format-publisher-address(reference)
    let ch = format-pages(fld(reference, "pages"))
    if pa == none {
      entry(au, yr, title-plain, units(g1, ch), note)
    } else {
      entry(au, yr, title-plain, g1, units(pa, ch), note)
    }
  } else if kind == "inproceedings" {
    let bt = tfld(reference, "booktitle")
    let in-bt = if bt == none { none } else { [In #emph(bt)] }
    let org = fld(reference, "organization")
    let tail = if fld(reference, "publisher") == none {
      org-or-pub(org, fld(reference, "address", "location"))
    } else {
      units(tex(org), format-publisher-address(reference))
    }
    entry(au, yr, title-plain,
      units(in-bt, format-bvolume(reference), format-number-series(reference),
        format-pages(fld(reference, "pages")), tail),
      note)
  } else if kind == "manual" {
    let oa = units(tfld(reference, "organization"), tfld(reference, "address", "location"))
    entry(au, yr, units(title-emph, format-edition(reference)), oa, note)
  } else if kind == "mastersthesis" or kind == "phdthesis" {
    let default-type = if kind == "mastersthesis" { "Master's thesis" } else { "Ph.D. thesis" }
    let ty = if typ == none or typ in ("mathesis", "phdthesis") { default-type } else { typ }
    let school = tfld(reference, "school", "institution")
    let ad = tfld(reference, "address", "location")
    if kind == "mastersthesis" {
      entry(au, yr, title-plain, units(tex(ty), school, ad, tfld(reference, "month")), note)
    } else {
      entry(au, yr, title-emph, units(tex(ty), school, ad), note)
    }
  } else if kind == "techreport" {
    let num = fld(reference, "number")
    let ty = if typ == none or typ == "techreport" { "Technical Report" } else { typ }
    let trn = if num == none { tex(bibtex-title-case(ty)) } else { tex(ty + tie-or-space(num) + num) }
    entry(au, yr, title-plain,
      units(trn, tfld(reference, "institution", "school"), tfld(reference, "address", "location")), note)
  } else if kind == "proceedings" {
    let tail = if fld(reference, "publisher") == none {
      org-or-pub(fld(reference, "organization"), fld(reference, "address", "location"))
    } else {
      join-blocks(tfld(reference, "organization"), format-publisher-address(reference))
    }
    entry(editors-block(reference), yr,
      units(title-emph, format-bvolume(reference), format-number-series(reference)),
      tail, note)
  } else if kind == "unpublished" {
    entry(au, yr, title-plain, note)
  } else {
    // misc and everything else
    entry(au, yr, title-plain, tfld(reference, "howpublished"), note)
  }
}

#let all-driver-names = (
  "article", "book", "booklet", "collection", "inbook", "incollection",
  "inproceedings", "dataset", "manual", "misc", "online", "patent", "periodical",
  "proceedings", "report", "thesis", "unpublished", "dummy",
)

#let cl-format-functions = {
  let d = (:)
  for n in all-driver-names { d.insert("driver-" + n, cl-driver) }
  d
}

// ---------------------------------------------------------------------------
// Sorting (sort.format.names + year + title), as in bib.sort.order
// ---------------------------------------------------------------------------

#let accents = (
  "ä": "a", "ö": "o", "ü": "u", "ß": "ss", "à": "a", "á": "a", "â": "a", "ã": "a", "å": "a",
  "è": "e", "é": "e", "ê": "e", "ë": "e", "ì": "i", "í": "i", "î": "i", "ï": "i",
  "ò": "o", "ó": "o", "ô": "o", "õ": "o", "ø": "o", "ù": "u", "ú": "u", "û": "u",
  "ç": "c", "ñ": "n", "ý": "y", "ÿ": "y", "ł": "l", "ć": "c", "č": "c", "š": "s", "ž": "z",
  "ř": "r", "ě": "e", "ő": "o", "ű": "u", "ğ": "g", "ı": "i", "ş": "s", "ń": "n", "ś": "s", "ź": "z", "ż": "z",
)

#let sortify(s) = {
  let s = lower(s).replace("-", " ")
  for (k, v) in accents.pairs() { s = s.replace(k, v) }
  s.replace(regex("[^\p{L}\p{N}\s]"), "")
}

#let sort-title(t) = {
  let t = t.replace(regex("[\{\}]"), "")
  for w in ("A ", "An ", "The ") {
    if t.starts-with(w) { t = t.slice(w.len()); break }
  }
  sortify(t)
}

/// Sorting function for `print-bibliography`: sort by author names
/// (family, given), then year, then title -- like compling.bst.
#let cl-sorting(reference) = {
  let kind = lower(reference.entry_type)
  let pick(a, b) = {
    let x = reference.fields.at(a, default: none)
    if x == none { reference.fields.at(b, default: none) } else { x }
  }
  let names = if kind in ("book", "inbook") { pick("parsed-author", "parsed-editor") }
    else if kind == "proceedings" { reference.fields.at("parsed-editor", default: none) }
    else { reference.fields.at("parsed-author", default: none) }
  let nstr = if names == none {
    sortify(reference.fields.at("key", default: ""))
  } else {
    names.enumerate().map(((i, n)) => {
      if is-others(n) and i == names.len() - 1 and i > 0 { "zzzzz" }
      else { sortify(n.family + "  " + n.given + "  " + n.at("suffix", default: "")) }
    }).join("   ")
  }
  nstr + "    " + sortify(reference.fields.at("year", default: "")) + "    " + sort-title(reference.fields.at("title", default: "")) + "    " + reference.fields.at("clorder", default: "")
}

// ---------------------------------------------------------------------------
// Bibliography
// ---------------------------------------------------------------------------

#let print-bibliography-keys = (
  "show-all", "filter", "title", "sorting", "resume-after", "reversed", "outlined",
  "name-fields", "labelname-fields", "grid-style",
)

/// Prints the "References" heading and the bibliography in compling style.
/// Named arguments that belong to `print-bibliography` (`show-all`, `filter`,
/// `title`, `sorting`, ...) are passed to it; all other named arguments are
/// forwarded to `format-reference`.
#let print-cl-bibliography(..pergamon-arguments) = {
  let named = pergamon-arguments.named()
  let pb-args = (:)
  let fr-args = (:)
  for (k, v) in named.pairs() {
    if k in print-bibliography-keys { pb-args.insert(k, v) } else { fr-args.insert(k, v) }
  }
  let title = pb-args.remove("title", default: "References")
  // \xhead*: 14pt + 12pt baselineskip above the heading baseline (25.9pt measured in COLI_template.pdf); the heading
  // baseline is 32.2pt below the previous baseline and 12.6pt above the first
  // entry baseline (with a 7pt line top edge: 25.2pt above, 4.93pt below).
  let heading-above = fr-args.remove("heading-above", default: 18.9 * 72 / 72.27 * 1pt)
  let heading-below = fr-args.remove("heading-below", default: 4.93pt)
  let user-grid = pb-args.remove("grid-style", default: (:))
  let user-fn = fr-args.remove("format-functions", default: (:))

  let fr-defaults = (
    reference-label: cl-cite-style.reference-label,
    name-format: "{family}, {given}",
    eval-mode: none,
    link-titles: false,
    print-eprint: false,
    format-functions: cl-format-functions + user-fn,
  )
  let inner = format-reference(..(fr-defaults + fr-args))

  // remember the original entry type and `type` field: Pergamon's type aliases
  // (techreport -> report, phdthesis -> thesis, ...) overwrite them.
  let cl-format-reference(index, reference) = {
    let r = reference
    r.fields.insert("cl-entry", lower(reference.entry_type))
    if "type" in reference.fields { r.fields.insert("cl-type", reference.fields.type) }
    inner(index, r)
  }

  if title != none {
    stretch-before(glue(heading-above, plus: 2 * 72 / 72.27 * 1pt))
    block(above: heading-above, below: heading-below, sticky: true,
      text(size: 10pt, weight: "bold", top-edge: 7pt, bottom-edge: "baseline", title))
  }
  {
    set text(size: 9pt, top-edge: 7pt, bottom-edge: "baseline")
    set par(justify: false, hanging-indent: 9.96pt, leading: 2.963pt, spacing: 2.963pt, linebreaks: "optimized")
    let pb-defaults = (
      format-reference: cl-format-reference,
      label-generator: cl-label-generator,
      sorting: cl-sorting,
      title: none,
      grid-style: (row-gutter: 2.963pt) + user-grid,
    )
    print-bibliography(..(pb-defaults + pb-args))
  }
}
