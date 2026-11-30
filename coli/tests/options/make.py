"""Generates matching LaTeX and Typst test documents for the clv2025 class
options (discussion, bookreview, brief, pubrec, index) from lipsum text.

    python3 make.py            # writes <option>.tex and <option>.typ
"""
import re, pathlib

LIPSUM = "/usr/share/texlive/texmf-dist/tex/latex/lipsum/lipsum.ltd.tex"
src = open(LIPSUM).read()
PARS = [" ".join(p.split()) for p in re.findall(r"\\NewLipsumPar\{% \{\d+\}\n(.*?)\}%", src, re.S)]
here = pathlib.Path(__file__).parent

def P(i):
    return PARS[i]

def tex_head(opt):
    # \@thefnmark is undefined when \pageonefooter is used without \thanks
    return ("\\documentclass[%s]{clv2025}\n\\usepackage{lipsum}\n\\makeatletter\\def\\@thefnmark{}\\makeatother\n" % opt)

FOOT = "This is a footnote with some text that is long enough to wrap onto a second line of the footnote area."

# ---------------------------------------------------------------- article-like
def article(opt, dochead):
    tex = tex_head(opt) + r"""\issue{vv}{nn}{2025}
\runningtitle{Running Title}
\runningauthor{Surname and Surname}
\begin{document}
\sptitle{%(dochead)s}
\title{An Example Title for a Squib That Is Long Enough to Wrap onto a Second Line}
\author{First Author$^{1}$, Second Author$^{2}$}
\affilblock{
    \affil{First Affiliation}
    \affil{Second Affiliation}
}
\pageonefooter{Submission received: DD Month YYYY; revised version received: DD Month YYYY; accepted for publication: DD Month YYYY.}
\maketitle
\begin{abstract}
%(p0)s
\end{abstract}

\section{Introduction}
%(p1)s

%(p2)s\footnote{%(foot)s}

\subsection{A Subsection}
%(p3)s

\begin{itemize}
\item %(s1)s
\item %(s2)s
\end{itemize}

%(p4)s

%(p5)s

\section{Discussion}
%(p6)s

%(p7)s

%(p8)s

%(p9)s
\end{document}
""" % dict(dochead=dochead, p0=P(0), p1=P(1), p2=P(2), p3=P(3), p4=P(4), p5=P(5), p6=P(6), p7=P(7), p8=P(8), p9=P(9),
           s1=P(10)[:200], s2=P(11)[:150], foot=FOOT)
    typ = r"""#import "../../lib.typ": *
#show: coli.with(
  %(option)s
  dochead: [%(dochead)s],
  title: [An Example Title for a Squib That Is Long Enough to Wrap onto a Second Line],
  authors: [First Author#super[1], Second Author#super[2]],
  affiliations: ([First Affiliation], [Second Affiliation]),
  abstract: [%(p0)s],
  running-title: [Running Title],
  running-author: [Surname and Surname],
  page-one-footer: [Submission received: DD Month YYYY; revised version received: DD Month YYYY; accepted for publication: DD Month YYYY.],
)

= Introduction
%(p1)s

%(p2)s#footnote[%(foot)s]

== A Subsection
%(p3)s

- %(s1)s
- %(s2)s

%(p4)s

%(p5)s

= Discussion
%(p6)s

%(p7)s

%(p8)s

%(p9)s
""" % dict(option=("style: \"%s\"," % opt) if opt in ("discussion",) else ("index: true," if opt == "index" else ""),
           dochead=dochead, p0=P(0), p1=P(1), p2=P(2), p3=P(3), p4=P(4), p5=P(5), p6=P(6), p7=P(7), p8=P(8), p9=P(9),
           s1=P(10)[:200], s2=P(11)[:150], foot=FOOT)
    return tex, typ

# ---------------------------------------------------------------- book review
def bookreview():
    d = dict(p=[P(i) for i in range(20)], foot=FOOT)
    tex = tex_head("bookreview") + r"""\issue{vv}{nn}{2025}
\begin{document}
\sptitle{Book Review}
\title{The Title of the Reviewed Book: With a Subtitle That Is Fairly Long}
\author{Book Author and Second Author}
\pubinfo{(University of Somewhere)\\Cambridge, MA: The MIT Press, 2025, xii+345 pp; hardbound, ISBN 978-0-000-00000-0}
\reviewer{Reviewer Name\\University of Elsewhere}
\maketitle

%(p0)s

%(p1)s\footnote{%(foot)s}

\begin{extract}
%(p2)s
\end{extract}

%(p3)s

\section{A Section in a Review}
%(p4)s

\begin{enumerate}
\item %(p5)s
\item %(p6)s
\end{enumerate}

%(p7)s

%(p8)s

%(p9)s

%(p10)s
\end{document}
"""
    tex = tex.replace("%(foot)s", FOOT)
    for i in range(20):
        tex = tex.replace("%%(p%d)s" % i, P(i))
    typ = r"""#import "../../lib.typ": *
#show: coli.with(
  style: "bookreview",
  dochead: [Book Review],
  title: [The Title of the Reviewed Book: With a Subtitle That Is Fairly Long],
  authors: [Book Author and Second Author],
  pubinfo: [(University of Somewhere) \ Cambridge, MA: The MIT Press, 2025, xii+345 pp; hardbound, ISBN 978-0-000-00000-0],
  reviewer: [Reviewer Name \ University of Elsewhere],
)

%(p0)s

%(p1)s#footnote[%(foot)s]

#extract[%(p2)s]

%(p3)s

= A Section in a Review
%(p4)s

+ %(p5)s
+ %(p6)s

%(p7)s

%(p8)s

%(p9)s

%(p10)s
"""
    typ = typ.replace("%(foot)s", FOOT)
    for i in range(20):
        typ = typ.replace("%%(p%d)s" % i, P(i))
    return tex, typ

# ---------------------------------------------------------------- briefly noted
def brief():
    tex = tex_head("brief") + r"""\issue{vv}{nn}{2025}
\begin{document}
\sptitle{Briefly Noted}
\title{The Title of the Noted Book}
\author{Book Author (editor)}
\pubinfo{(University of Somewhere)\\Springer, 2025, x+210 pp; paperbound, ISBN 978-0-000-00000-0}
\reviewer{Reviewer Name, University of Elsewhere}
\maketitle

%(p0)s

%(p1)s

\begin{itemize}
\item %(s1)s
\item %(s2)s
\end{itemize}

%(p2)s

\begin{extract}
%(p3)s
\end{extract}

%(p4)s

%(p5)s

%(p6)s

%(p7)s

%(p8)s

%(p9)s

%(p10)s

%(p11)s

%(p12)s\endbody
\end{document}
"""
    typ = r"""#import "../../lib.typ": *
#show: coli.with(
  style: "brief",
  dochead: [Briefly Noted],
  title: [The Title of the Noted Book],
  authors: [Book Author (editor)],
  pubinfo: [(University of Somewhere) \ Springer, 2025, x+210 pp; paperbound, ISBN 978-0-000-00000-0],
  reviewer: [Reviewer Name, University of Elsewhere],
)

%(p0)s

%(p1)s

- %(s1)s
- %(s2)s

%(p2)s

#extract[%(p3)s]

%(p4)s

%(p5)s

%(p6)s

%(p7)s

%(p8)s

%(p9)s

%(p10)s

%(p11)s

%(p12)s#endbody()
"""
    for t in ("tex", "typ"):
        s = locals()[t]
        s = s.replace("%(s1)s", P(20)[:200]).replace("%(s2)s", P(21)[:150])
        for i in range(20):
            s = s.replace("%%(p%d)s" % i, P(i))
        if t == "tex": tex = s
        else: typ = s
    return tex, typ

# ---------------------------------------------------------------- publications received
BOOKS = [("Title of Book %d: %s" % (i + 1, " ".join(P(30 + i).split()[:4]).rstrip(",.")),
          "Author %s and Another Author" % chr(65 + i % 26),
          "Publisher Press, 2025, %d pp; hardbound, ISBN 978-0-00-%06d-0" % (100 + 13 * i, i)) for i in range(28)]

def pubrec():
    entries_tex = "\n".join("\\bookinfo{%s}{%s\\\\%s}" % b for b in BOOKS)
    entries_typ = "\n".join("#bookinfo[%s][%s \\ %s]" % b for b in BOOKS)
    tex = tex_head("pubrec") + r"""\issue{vv}{nn}{2025}
\begin{document}
\sptitle{Publications Received}
\maketitle

%s

\section{Books Received}
%s
\end{document}
""" % (P(0), entries_tex)
    typ = r"""#import "../../lib.typ": *
#show: coli.with(
  style: "pubrec",
  dochead: [Publications Received],
)

%s

= Books Received
%s
""" % (P(0), entries_typ)
    return tex, typ

docs = {
    "discussion": article("discussion", "Squibs and Discussions"),
    "index": article("index", "Long Paper"),
    "bookreview": bookreview(),
    "brief": brief(),
    "pubrec": pubrec(),
}
for name, (tex, typ) in docs.items():
    (here / (name + ".tex")).write_text(tex)
    (here / (name + ".typ")).write_text(typ)
print("wrote", ", ".join(docs))
