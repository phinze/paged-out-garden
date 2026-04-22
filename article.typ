// Paged Out! Issue #9 — "Everybody Needs a Garden Server"
//
// Paged Out! page spec: usable area 174mm × 253mm on A4, with
// 22mm top/bottom margins and 18mm left/right margins.
// Body text ≥ 9pt.

#set page(
  paper: "a4",
  margin: (x: 18mm, y: 22mm),
)

#set text(
  font: "New Computer Modern",
  size: 10pt,
  lang: "en",
)

#set par(
  justify: true,
  leading: 0.58em,
  first-line-indent: 1em,
)

#show heading.where(level: 1): set text(size: 12pt, weight: "bold")
#show heading.where(level: 1): it => {
  set par(first-line-indent: 0pt)
  v(0.6em)
  it
  v(0.2em)
}

// Helper: hand-drawn image with hidden selectable text underneath.
// Visual readers see the drawing; PDF text extraction picks up the text.
#let drawn(alt, path, ..args) = {
  box[
    #hide[#alt]
    #place(top + left, image(path, ..args))
  ]
}

// ---- ARTICLE ----

#align(center)[
  #set par(first-line-indent: 0pt)
  #text(size: 16pt)[everybody needs a]
  #v(-0.2em)
  // TODO: swap for drawn(..) once drawings/title.png exists
  #text(size: 32pt, weight: "bold", tracking: 0.04em)[GARDEN SERVER]
]

#v(0.5em)

#align(center)[
  #set par(first-line-indent: 0pt)
  #text(size: 9pt, style: "italic")[by Paul Hinze]
]

#v(1em)

// Placeholder body — prose draft lands here.
#lorem(180)

#lorem(140)

#lorem(120)
