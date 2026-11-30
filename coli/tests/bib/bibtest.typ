#import "../../src/coli-pergamon.typ": *

#set page(width: 6.75in, height: 10in, margin: (left: 51pt, right: 51pt, top: 60pt, bottom: 60pt))
#set text(font: "TeX Gyre Pagella", size: 10pt, top-edge: 7pt, bottom-edge: "baseline")
#set par(leading: 4.955pt, spacing: 4.955pt, justify: true)

#add-cl-bib-resource(read("allrefs.bib"))

#show: cl-refsection

#text(weight: "bold")[1. Citations]

Parenthetical: @akmajian. Multiple: #citep("akmajian", "woods", "winograd"). Same author: #citep("article2", "article3").
With page: @woods[page 15]. Textual: #citet("woods")#[;] #citet("akmajian")#[;] #citet("Copestake2001")#[;] #citet("Aho:72")#[;] #citet("rasooli-tetrault-2015").
Two authors parenthetical #citep("andrew2007scalable"). Many authors #citep("abid2019gradio"). Prenote #citep("winograd", prefix: "see"). Year only #citeyear("woods"). Name only #citename("woods").

#print-cl-bibliography(show-all: true)
