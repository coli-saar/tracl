// This is a minimal starting document for tracoli, a Typst template for the
// journal Computational Linguistics.
// See https://typst.app/universe/package/tracoli for details.

#import "@preview/tracoli:0.1.0": *

#add-cl-bib-resource(read("references.bib"))

#show: coli.with(
  dochead: [Long Paper],
  title: [The Title of Your Article],
  authors: [Your Name#super[1], Second Author#super[2]],
  affiliations: (
    [Your Affiliation \ #h(1em)#email("your@email.edu")],
    [Second Affiliation],
  ),
  abstract: [#lorem(80)],
  running-title: [Short Title],
  running-author: [Name and Author],
  page-one-footer: [Action editor: {action editor name}. Submission received: DD Month YYYY; revised version received: DD Month YYYY; accepted for publication: DD Month YYYY.],
)

= Introduction

#lorem(120) #citet("article1")

#lorem(100)

#print-cl-bibliography()
