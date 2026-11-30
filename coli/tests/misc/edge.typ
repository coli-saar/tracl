#import "../../lib.typ": *
#add-cl-bib-resource(read("../bib/allrefs.bib"))
#show: coli.with(
  title: [A Short Title],
  authors: [Jane Doe],
  affiliations: [Some University \ #h(1em)#email("jane@example.org")],
  running-title: [Short Title], running-author: [Doe],
  manuscript: true,
  keywords: [parsing, semantics],
  abstract: [#lorem(40)],
)
= Intro
#lorem(60) @woods.

+ one
  + nested a
  + nested b
+ two

- bullet
  - inner

/ Term: Description of the term.

`raw text` and $x^2$ inline.

== Sub
#lorem(200)
#print-cl-bibliography()
