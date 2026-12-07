// =====================================================================
//  CV — Eric Bouchut (EN)  ·  source Typst
//  Palette: Soft Paper (print-safe spirit)
//  TIMELINE = true  -> blog version (vertical timeline)
//  TIMELINE = false -> ATS version  (plain list, no timeline)
//  Compile:  typst compile cv-en.typ CV-Bouchut-Eric-EN.pdf
// =====================================================================

// Blog build (default): timeline on.  ATS build: typst compile --input timeline=false
#let TIMELINE = sys.inputs.at("timeline", default: "true") != "false"

// Optional, and absent from every published build. `make -C cv` never passes
// it; only `make -C cv private` does, writing to the gitignored cv/private/.
// Keeping the default at `none` means the row simply does not exist rather
// than rendering empty, so the header is identical to today's when unset.
#let PHONE = sys.inputs.at("phone", default: none)

// ---- Design tokens --------------------------------------------------
#let accent    = rgb("#9E5A42")   // warm terracotta (section titles, rules, timeline)
#let ink       = rgb("#2E2A26")   // warm near-black (name, body)
#let muted     = rgb("#6b655d")   // warm gray
#let faint     = rgb("#8A5A44")   // spare terracotta, WCAG AA on paper -- no current user
#let rule-col  = rgb("#e4ddd2")   // hairline rules
#let linkcol   = rgb("#176A8C")   // sapphire links
#let name-fill = ink              // colour of the name in the header
#let page-fill = rgb("#FBF8F2")   // faint warm paper ground
#let TL        = 18pt             // timeline: gutter width / content indent

#let body-font    = ("Liberation Sans", "Helvetica", "Arial")
#let display-font = ("Poppins", "DejaVu Sans", "Liberation Sans")

// ---- Page and base text ---------------------------------------------
#set page(
  paper: "a4",
  margin: (x: 1.6cm, top: 1.3cm, bottom: 1.15cm),
  fill: page-fill,
)
#set text(font: body-font, size: 10pt, fill: ink, lang: "en")
#set par(justify: false, leading: 0.6em, spacing: 0.6em)
#show link: set text(fill: linkcol)

// ---- Helpers --------------------------------------------------------
#let section(title) = {
  block(above: 1.3em, below: 0.85em)[
    #text(font: display-font, size: 11pt, weight: 600, fill: accent)[
      #title
    ]
    #v(0.15em)
    #line(length: 100%, stroke: 0.6pt + rule-col)
  ]
}

// First line of an entry: role, company — place, with the dates on the right.
#let entry-head(role, org, loc, dates) = grid(
  // 4.8cm, not 3.5cm: the longest date in use, "January 2014 - November 2020",
  // measures 4.54cm at 9pt. Below that it wraps onto a second line, which also
  // doubles the head's height and drags the timeline node off the first line.
  // English months are WIDER than the French ones (cv-fr.typ needs only
  // 4.43cm), so the two files share the larger value, not the measured one.
  // Measure a new date before adding it: `measure()` inside a `#context`.
  columns: (1fr, 4.8cm),
  column-gutter: 10pt,
  align: (left + horizon, left + horizon),
  [
    #text(weight: "bold")[#role], #text(fill: accent, weight: "regular")[#org]
    #if loc != none [ #text(fill: muted)[— #loc]]
  ],
  text(fill: muted, size: 9pt)[#dates],
)

// One entry. With TIMELINE, the node is vertically centred on the FIRST LINE
// (the head row only); the description flows below, indented to match.
//
// `hollow: true` draws the node as a ring instead of a disc, for a period that
// exists but is not detailed here. Filled = detailed, hollow = there is more
// to see elsewhere; a reader takes that from the shape without being told.
// The paper-coloured interior masks the axis running behind it, so the ring
// reads as an open end rather than a bead threaded on the line.
#let entry(role, org, loc, dates, desc: none, hollow: false) = {
  let head = entry-head(role, org, loc, dates)
  let desc-body = if desc != none { text(fill: muted, size: 9.5pt)[#desc] }
  let node = if hollow {
    circle(radius: 3pt, fill: page-fill, stroke: 1pt + accent)
  } else {
    circle(radius: 3pt, fill: accent, stroke: 0.9pt + page-fill)
  }
  if TIMELINE {
    block(below: 1.15em)[
      #grid(
        columns: (TL, 1fr),
        column-gutter: 0pt,
        align: (center + horizon, left + horizon),
        node,
        head,
      )
      #if desc != none { pad(left: TL, top: 0.1em)[#desc-body] }
    ]
  } else {
    block(below: 1.15em)[
      #head
      #if desc != none { v(0.1em); desc-body }
    ]
  }
}

// The one recipe for a label: skill categories, experience sub-labels, the
// contact block and the education headings all use it, so the look is
// decided in a single place.
//
// Grey, not `faint`: faint (#8A5A44) and accent (#9E5A42) contrast with each
// other at only 1.10, so a terracotta label and the terracotta section title
// above it read as one tier. Moving labels to `muted` leaves terracotta to
// structure alone. Contrast on paper is unchanged: 5.44, against faint's 5.46.
//
// Regular, not bold, and tracked: uppercase + bold + accent colour was three
// emphasis signals on an element that is subordinate to the value beside it.
// Every text token sits between 4.96 and 5.70 against this paper, and going
// lighter would fail WCAG AA at 8.5pt, so hierarchy cannot come from
// lightness here -- only from spacing and weight.
//
// `caps` is the one thing that varies. Upper-casing is decorative on an
// ordinary word ("Programming"), but destructive on a name whose spelling
// carries meaning: upper("LinkedIn") loses the internal capital, and
// upper("E-mail") loses the correct form of the word. Those pass caps: false
// and skip the tracking with it -- spacing mixed case looks stretched, not
// set.
#let label-text(txt, caps: true) = {
  let shown = if caps { upper(txt) } else { txt }
  text(
    fill: muted,
    size: 8.5pt,
    tracking: if caps { 0.08em } else { 0pt },
  )[#shown]
}

// Wrapper that draws the continuous vertical axis behind the entries (blog only).
#let timeline(body) = {
  if TIMELINE {
    layout(size => {
      let h = measure(box(width: size.width, body)).height
      block(width: 100%)[
        #place(top + left, dx: TL / 2,
          rect(width: 1.2pt, height: h, fill: accent))
        #body
      ]
    })
  } else { body }
}

#let skillrow(cat, val) = block(below: 0.78em)[#grid(
  columns: (4.6cm, 1fr),
  row-gutter: 0.35em,
  column-gutter: 8pt,
  label-text(cat),
  text(fill: ink)[#val],
)]

// Education and certifications: the issuing body and year sit flush right,
// so the pairs form one column down each half of the section.
//
// The layout is decided per entry, at render time: `layout` gives the column
// width, `measure` the natural width of the title and of the pair. When both
// fit side by side the entry is one line; otherwise the pair drops to its own
// line, still flush right, so the column survives either way.
//
// Why not `#h(1fr)` on the title's line instead: the spring is consumed on
// the line it sits on, so as soon as that line overflows the pair is split
// and half of it strands on the next one, left-aligned.
//
// width: 100% matters too -- without it the block shrinks to its content and
// `align(right)` right-aligns inside that narrow box, so the pairs line up
// with nothing.
//
// The two gaps are deliberately unequal: row-gutter holds one entry together,
// `below` separates entries, so the second line reads as a separate fact
// rather than as the title running on.
#let credential(title, source) = block(width: 100%, below: 0.78em)[
  #layout(size => {
    let pair = text(fill: muted, size: 9pt)[#source]
    if measure(title).width + 12pt + measure(pair).width <= size.width {
      grid(
        columns: (1fr, auto),
        column-gutter: 12pt,
        align: (left + bottom, right + bottom),
        title, pair,
      )
    } else {
      grid(
        columns: (1fr,),
        row-gutter: 0.42em,
        title,
        align(right)[#pair],
      )
    }
  })
]

// =====================================================================
//  HEADER
// =====================================================================
#grid(
  columns: (1fr, auto),
  column-gutter: 16pt,
  align: (left + bottom, right + bottom),
  [
    #text(font: display-font, size: 26pt, weight: 600, fill: name-fill)[Eric Bouchut]
    #v(-0.2em)
    #text(size: 11pt, weight: "bold", fill: accent)[Software Engineer]
  ],
  align(left)[
    #set text(size: 9pt, fill: muted)
    // A grid, not line breaks: it puts every value on the same left edge, so the
    // labels read as a column instead of ragged prefixes. The label column is
    // `auto`, sized on the widest ("LinkedIn"), so adding a row shifts nothing.
    //
    // GitHub sits before LinkedIn on purpose: on a developer's CV the code
    // comes before the network profile.
    #grid(
      columns: (auto, auto),
      row-gutter: 0.35em,
      column-gutter: 8pt,
      align: (left + horizon, left + horizon),
      ..if PHONE != none {
        (label-text("Phone", caps: false),
         link("tel:" + PHONE.replace(" ", ""))[#PHONE])
      } else { () },
      label-text("E-mail", caps: false),
      link("mailto:EricBouchut@gmail.com")[EricBouchut\@gmail.com],
      label-text("Blog", caps: false),
      link("https://ericbouchut.com")[EricBouchut.com],
      label-text("GitHub", caps: false),
      link("https://github.com/ebouchut")[github.com/ebouchut],
      label-text("LinkedIn", caps: false),
      link("https://linkedin.com/in/ebouchut")[linkedin.com/in/ebouchut],
    )
  ],
)

#v(0.3em)
#line(length: 100%, stroke: 1.2pt + accent)

// =====================================================================
//  PROFILE
// =====================================================================
#section[Profile]

Backend-focused software engineer with over 30 years of experience and strong
Java expertise. At home in distributed, remote teams, I have worked across every
kind of organization and contributed to open-source projects. I enjoy explaining
and sharing what I know, learning in public, and keeping up with technology —
especially software architecture, which comes into its own with AI.

// =====================================================================
//  SKILLS
// =====================================================================
#section[Skills]

#skillrow("Programming", "Java, Spring Boot, Ruby, Ruby on Rails, Python, Shell, SQL")
#skillrow("Databases", "PostgreSQL, MySQL")
#skillrow("Systems and Cloud", "Linux, Windows — Docker, Docker Compose — CI/CD (GitHub Actions), Git")
#skillrow("Web", "HTTP, HTML, CSS, JavaScript, Node.js — REST, MVC")
#skillrow("Methodologies", "Agile, Scrum, TDD, Design Patterns — remote teamwork, technical documentation")
#skillrow("Cybersecurity", "Risk management, DevSecOps (CI/CD), secure programming (Python), pentesting (Metasploit, Nmap, Scapy)")

// =====================================================================
//  PROFESSIONAL EXPERIENCE
// =====================================================================
#section[Professional Experience]

#timeline[
  #entry(
    "Web Developer (Java, Spring Boot)", "Eureka", "Martigues, France", "June 2025 – October 2026",
    desc: [Built responsive web applications, including #link("https://github.com/ebouchut/learn-dev")[learn-dev], a programming-learning platform.],
  )
  #entry(
    "Open Source Contributor", "Loop and Trio", "Remote", "Since January 2023",
    desc: [Co-write and maintain the documentation for #link("https://loopdocs.org")[Loop] and #link("https://triodocs.org/")[Trio], open-source Automated Insulin-Delivery systems for Type 1 diabetes, within a distributed 40-person team. Configure the build and CI/CD pipeline.],
  )
  #entry(
    "Backend Ruby on Rails Developer", "HostnFly", "Paris (remote)", "April 2022 – October 2022",
    desc: [Development and maintenance of the concierge back-office for letting flats on Airbnb and BookingSync, with an AI optimizing price and duration.],
  )
  #entry(
    "Ruby on Rails and Java Developer", "LD Mobile / S4M / Locala", "Marseille", "January 2014 – November 2020",
    desc: [Full-stack developer in a team of 9 on a self-service mobile advertising platform (programmatic, real-time bidding). Built the REST API exposing the ad-buying platform as a service; developed Rails front-office and Java back-end features; worked with Storm, Cassandra and Kafka to handle high request volumes. Created a technical knowledge base and the git-flow manual adopted as the team reference. Level-3 support on complex production issues.],
  )
  #entry(
    "Web Developer", "Antidot", "Lambesc", "June 2010 – December 2013",
    desc: [Designed and built the search-widget technology (Java, GWT) behind #link("https://www.fluidtopics.com")[Fluid Topics], Antidot’s flagship product: embeddable components to query, filter and display enterprise search results.],
  )
  #entry(
    "Earlier experience",
    [#link("https://www.ericbouchut.com/en/blog/cv/#earlier-experience-1991-2009")[detailed on the blog CV]],
    none,
    "1991 – 2009",
    hollow: true,
  )
]
#v(0.3em)


// =====================================================================
//  SOFT SKILLS
// =====================================================================
// A horizontal band of pills, between the timeline and the credentials.
//
// Not the timeline's filled dot: that mark means "a position in time", and
// reusing it here put six more dots 4pt from the timeline's own column, so
// the eye read one continuous run of dots into the chronology.
//
// Grey and hairline-bordered on purpose -- the pills add a shape, not a
// colour, so terracotta stays reserved for structure and these stay
// subordinate. One row also extracts as one clean line for an ATS, where a
// two-column grid interleaves its columns into false pairs.
#section[Soft Skills]

// Indented to TL so the pills start on the same left edge as the experience
// entries above, which puts the two content columns in line. Conditional on
// TIMELINE for the same reason `entry` is: the ATS build has no vertical rule
// and no nodes, so an indent there would align with nothing.
#pad(left: if TIMELINE { TL } else { 0pt })[
  #for t in ("Rigorous", "Mentor", "Adaptable", "Curious", "Critical thinking", "System thinking") [
    #box(
      inset: (x: 7pt, y: 4pt),
      outset: (y: 2pt),
      stroke: 0.5pt + rule-col,
      radius: 8pt,
      fill: white.transparentize(40%),
      text(size: 9pt, fill: muted)[#t],
    )#h(4pt)
  ]
]

// =====================================================================
//  EDUCATION AND CERTIFICATIONS
// =====================================================================
#section[Education]

#grid(
  columns: (1fr, 1fr),
  column-gutter: 20pt,
  [
    #label-text("Programs")
    #v(0.6em)
    #credential([*Web and Mobile Web Developer Program*], [La Plateforme — 2025 – 2026])
    #credential([*POEC Cybersecurity*], [M2i — 2024])

    #v(0.8em)
    #label-text("Degrees")
    #v(0.3em)
    #credential([*University Diploma in Human-Machine Interfaces and Networks*], [Aix-Marseille University — 1990])
    #credential([*Two-Year Diploma in Computer Science (DUT)*], [IUT Aix-en-Provence — 1989])
  ],
  [
    #label-text("Certifications")
    #v(0.6em)
    #credential([*Web and Mobile Web Developer* (RNCP Level 5)], [Ministère du travail — 2026])
    #credential([*Tosa Python 3*], [Isograd — 2024])
    #credential([#link("https://certificate.bcdiploma.com/check/8AEFB8EA0140B750A45B5C30C13E2F320F2D746A07337296DAB5FF4D23789757ZmlaRlRBZHB6NTJtVEdObFQ1RUt4MEllUFJQRVRGYWxnZEx4Qjl6QmF1Y2Y0Wkll")[*Blockchain Developer*]], [Alyra — 2021])

    #v(0.8em)
    #label-text("Languages")
    #v(0.3em)
    #credential([*English* — #link("https://cert.efset.org/4ybGYX")[C1 (advanced)]], [EF SET — 2024])
    *French* — native
  ],
)
