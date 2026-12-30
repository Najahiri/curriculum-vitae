# CV

```
cv.typ          settings (language, profile, cover, photo, availability,
                references, contact) + order of the sections
template.typ    layout; colours and spacing are the "design tokens" at the top
build.sh        builds every variant into out/<profile>/ (out-web/ for the website)
data/           all the text, one CSV per section
Images/         photo (profile-800.jpg is the light copy used in the PDF)
```

## Build

```
./build.sh                    # out/{data,dev,sci,ops}/Dimonte - {Curriculum Vitae,Lebenslauf,CV}.pdf
                              # and out/rse/Dimonte - Curriculum Vitae.pdf (English only)
./build.sh dev de             # one variant (out/dev/Dimonte - Lebenslauf.pdf)
REFERENCES=false ./build.sh   # copy for the website, into out-web/{data,dev,sci,ops,rse}/
typst compile --input profile=dev --input lang=it cv.typ
typst compile --input cover=true cv.typ          # old full-page cover
typst compile --input references=false cv.typ    # references "on request"
typst compile --input profile=* cv.typ           # preview of every tagged row
```

`build.sh` uses the Funnel Sans copy in `Font/` (or `FONTS=<folder> ./build.sh`).
File names follow the language: `Curriculum Vitae` (en), `Lebenslauf` (de), `CV` (it).

Two versions of every CV: `out/` for applications, with the references' names
and phone numbers, and `out-web/` for the website, where the References section
only says "Available on request" so their numbers are not published.

Availability (`available` in `cv.typ`): a date prints "Available from <date>",
`"now"` prints "Available immediately", `none` hides the line.

## Profiles

Every CSV has a `profiles` column:

- `all` — in every CV
- `data`, `dev`, `sci`, `ops`, `rse`, or several like `data sci` — only in those versions
- empty — never shown (replaces commenting a line out)

The five profiles: `data` (data science), `dev` (software development),
`sci` (academic), `ops` (Linux / DevOps / platform) and `rse` (research
software engineering, English only). What changes between
them: title and summary (`headline.csv`, one row per profile — required), some
job bullets (`job-points.csv`) and the skills table (`skills.csv`).
Publications and talks appear as a one-line summary (`research.csv`) in `data`
and `dev`, and as full lists (`publications.csv`, `talks.csv`) in `sci`.

`ops` also differs in structure, all through tagged rows:

- an Infrastructure Project section before the experience (`projects.csv`,
  `project-points.csv`);
- its own copies of some rows: `mylife-ops` in `jobs.csv` (different Tech
  line), and `academic`, which replaces the Basel and SISSA entries;
- Coordination & Community (`community.csv`) instead of Engagement &
  Interests (`engagement.csv`);
- an extra link line in the header (`link_label_*` and `link_*` in
  `headline.csv`).

The `rse` version reuses many `ops` rows, but has its own project entries
(`infra-rse`, `raglette`) in a section called "Projects" (see `cv.typ`). Its
own rows are only filled in English; `build.sh` skips the other languages.

A section whose CSV has no rows for the profile is left out (marked `(*)` in
`cv.typ`).

`headline.csv` also stores a research-IT version of the `ops` summary, with an
empty `profiles` cell. To use it, tag it `ops` and empty the tag of the
current `ops` row.

To add a profile: give it a row in `headline.csv`, tag the rows it should
show, and add its name to `PROFILES` in `build.sh`.

## Editing the CSV files

- **One row = one entry**, shown in the order of the file.
- **Languages:** a column ending in `_en`, `_de`, `_it` holds that language.
  A column without a suffix (e.g. `tech`, `items`) is used for all languages;
  if both exist, the language column wins when it is not empty.
- **Formatting:** cells are Typst markup — `*bold*`, `_italic_`.
  Escape special characters: `C\#` for `#`, `\~` for `~`, `\$` for `$`.
- **Quotes:** wrap a cell in `"…"` if it contains a comma; write `""` for a literal `"`.
- **Dates:** `start` / `end` as `YYYY-MM` (printed `MM.YYYY`) or `YYYY`.
  `end` = `now` prints "present"; an empty `end` prints a single date.
- **Jobs:** bullets live in `job-points.csv` (the `job` column must match an
  `id` in `jobs.csv`). Optional columns: `note` (small grey line under the
  title, for contract details), `summary`, `tech` (grey "Tech:" line).
  `projects.csv` and `project-points.csv` work the same way.
- **Links:** `#link("https://…")[text]` in a cell (write `""` for each `"`);
  wrap it in `#box(…)` to keep a long URL on one line.
- **Publications:** `research.csv` holds the one-line summary shown in the
  data/dev versions — update its counts when you add a paper or talk, and
  the counts in the `sci` summary in `headline.csv`.
- **Header facts** (date of birth, citizenship) are the `short_*` columns of
  `personal.csv`.
- **Fixed words** (section titles, "present", "Available from", …) are in `labels.csv`.
