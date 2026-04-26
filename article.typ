// Paged Out! Issue #9 — "Everybody Needs a Garden Server"
//
// Paged Out! page spec: usable area 174mm × 253mm on A4, with
// 22mm top/bottom margins and 18mm left/right margins.
// Body text ≥ 9pt.

#set page(
  paper: "a4",
  margin: (x: 18mm, top: 10mm, bottom: 28mm),
  footer: align(center)[
    #hide[by Paul Hinze aka phinze. see links @ http://inze.ph/pog]
    #link("http://inze.ph/pog")[#image("drawings/footer.png", width: 130mm)]
  ],
  footer-descent: -8mm,
)

#set text(
  font: "New Computer Modern",
  size: 9pt,
  lang: "en",
)

#set par(
  justify: true,
  leading: 0.5em,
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
  #hide[Hey you! Go set up a Garden Server]
  #image("drawings/title.png", width: 130mm)
]

#v(0.4em)

#import "@preview/meander:0.4.2"

#meander.reflow({
  import meander: *

  placed(
    top + right,
    dx: 0mm, dy: 32mm,
    boundary: contour.margin(2mm) + contour.ascii-art(read("drawings/pot.contour")),
    [
      #hide[a potted plant with three leaves]
      #image("drawings/pot.png", width: 22mm)
    ],
  )

  placed(
    bottom + left,
    dx: 0mm, dy: 0mm,
    boundary: contour.margin(2mm) + contour.ascii-art(read("drawings/planter.contour")),
    [
      #hide[plants growing together in a planter box]
      #image("drawings/planter.png", width: 44mm)
    ],
  )

  container(width: 50% - 2.5mm, margin: 2.5mm)
  container(margin: 2.5mm)

  content[
    Any piece of software you make for yourself starts the same way, as a friction point you want to smooth or a "huh, wouldn't it be cool if."
    Between that seed and a thing that's alive, a lot pushes back: the motivation to start, the patience to keep going, the resilience to debug all the weird ways you didn't expect it to break.
    Those get a lot of attention.
    But something else pushes back too, quieter, that I think is underestimated: where will the thing live when it's done?

    A lot of software is happy on your laptop and never needs to leave it.
    But other ideas only come alive when something else can reach them: your phone at lunch, a friend hitting a link, anything that isn't you at your desk.
    Those are the ones that need a place.

    I've noticed something powerful happens when you've answered the #emph[where] before you start.
    When you know where the thing is going to run, your brain gets room to stretch.
    I've taken to calling these garden servers, inspired by Hannah Ilea's lovely "houseplant programming" article about writing and tending software for yourself.
    I think the concept extends nicely: same instinct to plant and tend, with room for more than one thing, reachable by someone who isn't you.
    Once you've set up the first plot, the second is almost free: another subdomain, another process, another half-formed idea that suddenly has somewhere to go.
    This is when you start catching a groove.

    You'll need a plot, though.
    Catch is, the internet has a landlord problem.
    A few big ones own the space where everything happens, and they change the rules when it suits them.
    It's tough to find a place for a basement show.

    Here's the good news.
    The ingredients are almost embarrassingly portable.
    A domain, once registered, points anywhere and holds unlimited subdomains.
    A Linux box, plugged in and online, runs as many processes as you give it room for.
    Point one at the other, and anyone with a browser can find what you put there.
    The radical magic at the core of the web is down there, under the landlord layer, waiting for anyone who wants to use it.
    Your plot is portable.

    A garden #emph[server] is a patch of ground you can point at.
    One small box you named, somewhere you trust enough, already running, already easy to deploy to.
    A place where the small things you make can go to live: a phone number that picks up and tells you a joke, a 24-hour livestream of your bird feeder, a guestbook nobody signs but you check anyway.
    None of it scales. All of it is alive.

    I had a garden server for years before I knew what to call it.
    A small box in my basement, on my tailnet, running Nomad with a handful of personal apps.
    Recently I struck out onto the open internet with a four-euro Hetzner VM, partially because I wanted to dogfood Miren, the deployment system I work on, but mostly because I wanted to host my own blog instead of relying on the free-but-faceless landlord that is GitHub Pages.
    I named it #emph[selkie], after the shape-shifting seal from Scottish folklore: a small creature bobbing along on the open sea.
    You're talking to him when you're reading my blog.

    Selkie went well enough that last week I rented another four-euro box to share with a group.
    We call ourselves FriendConf: a handful of us who take turns giving each other talks.
    We'd been hopping between free "share your availability" tools, so when I found one I could self-host, I stood it up at friendconf.club for the next round, then opened the gate.
    With Miren, any of us can claim a subdomain and plant what we want.
    Maybe we'll write a custom scheduler eventually.
    Selkie is my backyard garden.
    Friendconf is our community plot.
    I'm excited to see what grows.

    Your software wants a place to live.
    Rent a little box, claim a name, plant something.
    Tend it when you think of it.
    Let's grow some software.
  ]
})
