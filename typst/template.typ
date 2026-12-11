// template.typ — layout and helpers for the CV.
//
// All text lives in data/*.csv; the settings and the order of the sections
// live in cv.typ. You only need to touch this file to change the look.

// ---------------------------------------------------------------------------
// Design tokens — every colour and distance in the CV comes from this list.

#let accent = black          // section titles, rules, availability
#let gray = rgb("4D4D4D")    // dates, places, notes
#let date-width = 1.25in     // left column with the dates
#let gutter = 12pt           // space between date column and text
#let section-gap = 1.4em     // above a section title
#let entry-gap = 0.8em       // between two entries, and below a section title
#let line-gap = 0.55em       // between lines, paragraphs and bullets
#let photo-size = 3.4cm      // photo in the header (not the cover page)

// ---------------------------------------------------------------------------
// Reading the data

// Loads data/<name>.csv as a list of rows; each row is a dictionary keyed by
// the column headers.
#let load(name) = csv("data/" + name + ".csv", row-type: dictionary)

// Which rows appear is decided by the `profiles` column:
//   all        → in every CV
//   dev data   → only when building with profile "dev" or "data"
//   (empty)    → never (the CSV equivalent of commenting a line out)
// The special profile "*" shows every row with a non-empty cell (preview).
#let visible(row, profile) = {
  let tags = row.at("profiles", default: "all").split(" ").filter(t => t != "")
  if profile == "*" { tags.len() > 0 } else { "all" in tags or profile in tags }
}

#let rows(name, cfg) = load(name).filter(r => visible(r, cfg.profile))

// Title and summary of the active profile: every profile needs its own row
// in headline.csv.
#let headline(cfg) = {
  let h = rows("headline", cfg)
  assert(h.len() > 0, message: "data/headline.csv has no row for profile \"" + cfg.profile + "\"")
  h.first()
}

// Raw cell of `field` in the active language: the `field_en` / `field_de` /
// `field_it` column, or a language-neutral `field` column when that is empty
// or missing ("" if neither is filled).
#let cell(row, field, cfg) = {
  let s = row.at(field + "_" + cfg.language, default: "")
  if s == "" { row.at(field, default: "") } else { s }
}

// The same cell as content. Cells are Typst markup, so *bold*, _italic_ and
// C\# work.
#let tr(row, field, cfg) = {
  let s = cell(row, field, cfg)
  if s == "" { none } else { eval(s, mode: "markup") }
}

// Fixed words (section titles, "present", …) from labels.csv.
#let labels = load("labels").map(r => (r.key, r)).to-dict()
#let label(key, cfg) = tr(labels.at(key), "text", cfg)

// Dates: "2022-10" prints as "10.2022", "2019" stays "2019".
// `end` empty → single date; `end` = "now" → "… – present".
#let fmt-date(d) = if d.contains("-") {
  let (year, month) = d.split("-")
  month + "." + year
} else { d }

#let period(row, cfg) = {
  let start = fmt-date(row.start)
  let end = row.at("end", default: "")
  if end == "" [#start] else if end == "now" [#start – #label("now", cfg)] else [#start – #fmt-date(end)]
}

// "Available from <date>", or "Available immediately" when `available` is "now".
#let availability(cfg) = if cfg.available == "now" { label("available-now", cfg) } else [#label("available", cfg) #cfg.available]

// ---------------------------------------------------------------------------
// Building blocks

// Section title with a rule, vertically centred on the title.
// `sticky` keeps the title on the same page as the first entry.
#let section(title) = block(above: section-gap, below: entry-gap, sticky: true, grid(
  columns: (auto, 1fr),
  column-gutter: 8pt,
  align: horizon,
  text(size: 15pt, fill: accent, title), line(length: 100%, stroke: 0.8pt + accent),
))

// Grey italic sub-title inside a section (e.g. "Publications").
#let subsection(title) = block(above: entry-gap, below: entry-gap, sticky: true,
  pad(left: date-width + gutter, text(fill: gray, style: "italic", title)))

// One entry: centred date on the left, content on the right.
// Entries are never split across two pages.
#let entry(date, body) = block(spacing: entry-gap, breakable: false, grid(
  columns: (date-width, 1fr),
  column-gutter: gutter,
  align(center, text(fill: gray, date)),
  body,
))

// Content of an entry: "Title | Place", then optional grey note, summary,
// bullet points and a grey "Tech:" line, all separated by `line-gap`.
#let entry-body(title, place, note: none, summary: none, points: (), tech: none, cfg: none) = {
  set block(spacing: line-gap)
  let parts = ([#strong(title)#if place != none [ #text(fill: gray)[|] #emph(place)]],)
  if note != none { parts.push(text(fill: gray, size: 0.9em, note)) }
  if summary != none { parts.push(summary) }
  if points.len() > 0 { parts.push(list(..points)) }
  if tech != none { parts.push(text(fill: gray, size: 0.9em)[#emph(label("tech", cfg)): #tech]) }
  parts.join(parbreak())
}

// Rows of "label | text" aligned on the date column (skills).
#let label-rows(items) = block(spacing: entry-gap, grid(
  columns: (date-width, 1fr),
  column-gutter: gutter,
  row-gutter: line-gap + 0.15em,
  ..items.map(((left, right)) => (align(center, text(fill: gray, left)), right)).flatten(),
))

// ---------------------------------------------------------------------------
// Page setup — use as `#show: cv-setup.with(cfg)`

#let cv-setup(cfg, body) = {
  set document(title: cfg.name + " — CV", author: cfg.name)
  set page(paper: "a4", margin: (x: 0.75in, y: 0.65in), numbering: "1/1")
  // Ragged right without hyphenation: narrow CV columns justify badly.
  set text(font: "Funnel Sans", size: 10pt, lang: cfg.language, hyphenate: false)
  set par(leading: line-gap, spacing: line-gap, justify: false)
  set list(marker: [•], indent: 0pt, body-indent: 0.5em, spacing: line-gap)
  body
}

// ---------------------------------------------------------------------------
// Header (default first page)

#let header(cfg) = {
  let h = headline(cfg)
  // Contact details in two columns: about me | how to reach me.
  let about = rows("personal", cfg).map(r => tr(r, "short", cfg)).filter(x => x != none)
  about.push(cfg.address)
  let reach = (
    cfg.phone,
    link("mailto:" + cfg.email, cfg.email),
    link("https://" + cfg.website, cfg.website),
    link("https://www." + cfg.linkedin, cfg.linkedin),
    link("https://" + cfg.github, cfg.github),
  )
  // Optional extra link of the profile (headline.csv: link_label_*, link_*),
  // on its own line under both columns.
  let extra = cell(h, "link", cfg)
  // Only the name is larger than the body text.
  let info = stack(
    text(size: 20pt, weight: "bold", cfg.name),
    entry-gap,
    tr(h, "title", cfg),
    entry-gap * 1.5,
    text(fill: gray, grid(
      columns: 2,
      column-gutter: 2em,
      align: top,
      about.join(linebreak()), reach.join(linebreak()),
    )),
    ..if extra != "" {(
      line-gap,
      text(fill: gray)[#tr(h, "link_label", cfg): #link("https://" + extra, extra)],
    )},
    // Availability on its own line, so it stands out.
    ..if cfg.available != none {(
      entry-gap,
      text(fill: accent, weight: "bold", availability(cfg)),
    )},
  )
  // Photo with the motto underneath, as on the cover page.
  let side = align(center, stack(
    spacing: line-gap,
    if cfg.photo != none { box(clip: true, radius: 6pt, image(cfg.photo, width: photo-size)) },
    emph(label("motto", cfg)),
  ))
  grid(
    columns: (1fr, auto),
    column-gutter: 18pt,
    align: horizon,
    info,
    side,
  )
  block(above: entry-gap * 1.5, below: 0pt, tr(h, "summary", cfg))
}

// ---------------------------------------------------------------------------
// Cover page (set `cover: true` in cv.typ)

#let references-grid(cfg) = {
  let refs = rows("references", cfg)
  // Each reference is a box as wide as its text (left-aligned inside);
  // the boxes are spread across the line with equal gaps between them.
  grid(
    columns: refs.map(_ => (auto,)).join((1fr,)),
    align: left,
    ..refs.map(r => ([#strong(r.name) \ #r.company \ #r.phone],)).join(([],)),
  )
}

#let front-page(cfg) = {
  let h = headline(cfg)
  align(center)[
    #v(20pt)
    #text(size: 24pt, weight: "bold", fill: accent)[#cfg.name]
    #v(6pt)
    #text(size: 13pt, tr(h, "title", cfg))
    #v(20pt)
    #line(length: 80%, stroke: 0.8pt + accent)
    #v(20pt)
    #if cfg.photo != none [
      #box(clip: true, radius: 6pt, image(cfg.photo, width: 7cm))
    ]
    #v(20pt)
    #emph[#text(size: 16pt)[#label("motto", cfg)]]
    #v(1fr)
    #block(width: 80%, align(left, tr(h, "summary", cfg)))
    #v(1fr)
    #emph[#label("references", cfg)]
    #v(1em)
    #if cfg.references { block(width: 75%, references-grid(cfg)) } else { label("references-on-request", cfg) }
    #v(1fr)
    #line(length: 80%, stroke: 0.8pt + accent)
    #v(20pt)
    #cfg.address \
    #link("mailto:" + cfg.email, cfg.email) · #cfg.phone \
    #link("https://" + cfg.website, cfg.website) · #link("https://www." + cfg.linkedin, cfg.linkedin) · #link("https://" + cfg.github, cfg.github)
    #if cfg.available != none [ \ #text(fill: accent, weight: "bold", availability(cfg))]
  ]
}

#let personal-info(cfg) = {
  let items = rows("personal", cfg)
  section(label("personal-info", cfg))
  block(spacing: entry-gap, table(
    columns: (1fr,) * items.len(),
    align: center,
    stroke: none,
    ..items.map(r => tr(r, "label", cfg)),
    ..items.map(r => strong(tr(r, "value", cfg))),
  ))
}

// ---------------------------------------------------------------------------
// Sections

// Entries with bullet points: jobs.csv + job-points.csv (experience),
// projects.csv + project-points.csv. A point belongs to the entry whose `id`
// is in its `job` column. Left out when the profile has no entries.
#let job-list(file, points-file, title-key, cfg) = {
  let entries = rows(file, cfg)
  if entries.len() == 0 { return }
  let points = rows(points-file, cfg)
  section(label(title-key, cfg))
  for job in entries {
    entry(period(job, cfg), entry-body(
      tr(job, "title", cfg),
      tr(job, "place", cfg),
      note: tr(job, "note", cfg),
      summary: tr(job, "summary", cfg),
      points: points.filter(p => p.job == job.id).map(p => tr(p, "text", cfg)),
      tech: tr(job, "tech", cfg),
      cfg: cfg,
    ))
  }
}

// Generic dated list: education.csv, training.csv, research.csv.
#let dated-entries(file, cfg) = for r in rows(file, cfg) {
  entry(period(r, cfg), entry-body(
    tr(r, "title", cfg),
    tr(r, "place", cfg),
    summary: tr(r, "description", cfg),
  ))
}

#let dated-list(file, title-key, cfg) = {
  section(label(title-key, cfg))
  dated-entries(file, cfg)
}

// Compact summary (research.csv) and/or full lists (publications.csv,
// talks.csv), depending on which rows the profile selects.
#let publications-and-talks(cfg) = {
  let pubs = rows("publications", cfg)
  let talks = rows("talks", cfg)
  if rows("research", cfg).len() + pubs.len() + talks.len() == 0 { return }
  section(label("publications-talks", cfg))
  dated-entries("research", cfg)
  if pubs.len() > 0 {
    subsection(label("publications", cfg))
    for p in pubs {
      entry(p.year, entry-body(tr(p, "title", cfg), tr(p, "journal", cfg), summary: tr(p, "authors", cfg)))
    }
  }
  if talks.len() > 0 {
    subsection(label("talks", cfg))
    for t in talks {
      entry(period(t, cfg), entry-body(
        tr(t, "event", cfg),
        tr(t, "place", cfg),
        summary: [#label(t.kind, cfg): "#tr(t, "title", cfg)"],
      ))
    }
  }
}

#let skills(cfg) = {
  section(label("skills", cfg))
  let items = rows("skills", cfg).map(s => (tr(s, "group", cfg), tr(s, "items", cfg)))
  let langs = rows("languages", cfg).map(l => [#tr(l, "name", cfg) (#tr(l, "level", cfg))]).join(" · ")
  items.push((label("languages", cfg), langs))
  label-rows(items)
}

// Plain bullet list (engagement.csv, community.csv). Left out when the
// profile has no rows.
#let bullet-list(file, title-key, cfg) = {
  let items = rows(file, cfg)
  if items.len() == 0 { return }
  section(label(title-key, cfg))
  block(spacing: entry-gap, list(..items.map(r => tr(r, "text", cfg))))
}

// Names and phone numbers, or "Available on request" when `references` is
// false in cv.typ (the copy on the website).
#let references(cfg) = {
  section(label("references", cfg))
  block(spacing: entry-gap, if cfg.references { references-grid(cfg) } else { label("references-on-request", cfg) })
}
