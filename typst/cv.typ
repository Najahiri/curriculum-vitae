// Daniele Dimonte — CV
//
// Text:    data/*.csv (one row per entry, columns *_en / *_de / *_it)
// Layout:  template.typ
// Build:   ./build.sh                     → all variants into out/
//          typst compile --input lang=de --input profile=dev cv.typ

#import "template.typ": *

// ---------------------------------------------------------------------------
// Settings

#let cfg = (
  // "en", "de" or "it" (--input lang=…)
  language: sys.inputs.at("lang", default: "en"),

  // "data", "dev", "sci", "ops" or "rse": rows tagged `all` always appear, plus the
  // rows tagged with this profile. "*" shows every tagged row (--input profile=…)
  profile: sys.inputs.at("profile", default: "data"),

  // true → old full-page cover with large photo; false → compact header.
  cover: sys.inputs.at("cover", default: "false") == "true",

  // Set to `none` to print the CV without a photograph.
  photo: "Images/profile-800.jpg",

  // Shown in the header: a date ("01.12.2026" → "Available from 01.12.2026"),
  // "now" (→ "Available immediately"), or `none` to hide.
  available: "now",

  // true → names and phone numbers of the references (applications);
  // false → "Available on request" (the copy on the website).
  // --input references=false, or REFERENCES=false ./build.sh
  references: sys.inputs.at("references", default: "true") == "true",

  name: "Daniele Dimonte",
  address: "Donnerbühlweg 39, 3012 Bern",
  email: "daniele@dimonte.me",
  phone: "+41 77 501 78 58",
  website: "daniele.dimonte.ch",
  linkedin: "linkedin.com/in/daniele-dimonte",
  github: "github.com/Najahiri",
)

#show: cv-setup.with(cfg)

// ---------------------------------------------------------------------------
// Document — reorder, remove or add sections here. Sections marked (*) are
// left out when the profile has no rows in their CSV.

#if cfg.cover {
  front-page(cfg)
  pagebreak()
  personal-info(cfg)
} else {
  header(cfg)
}

// `rse` has more than one project, so its section is called "Projects".
#let projects-title = if cfg.profile == "rse" { "projects-rse" } else { "projects" }
#job-list("projects", "project-points", projects-title, cfg)  // (*)
#job-list("jobs", "job-points", "experience", cfg)
#dated-list("education", "education", cfg)
#dated-list("training", "further-education", cfg)
#publications-and-talks(cfg)                                 // (*)
#skills(cfg)
#bullet-list("engagement", "engagement", cfg)                // (*)
#bullet-list("community", "community", cfg)                  // (*)

#if not cfg.cover { references(cfg) }
