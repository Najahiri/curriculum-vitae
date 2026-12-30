# Curriculum Vitae

My CV in English, German and Italian, written in [Typst](https://typst.app).

## Folders

```
.
└── typst/
    ├── cv.typ              settings and order of the sections
    ├── template.typ        layout
    ├── data/               all the text, one CSV per section
    ├── Font/               Funnel Sans
    ├── Images/             photo
    ├── build.sh            build script
    ├── out/                PDFs for applications (with references)
    │   ├── data/           data science profile
    │   ├── dev/            software development profile
    │   ├── sci/            academic profile
    │   ├── ops/            Linux / DevOps / platform profile
    │   └── rse/            research software engineering profile (English only)
    └── out-web/            PDFs for the website (references on request), same folders
```

## Build

Needs [typst](https://typst.app).

```
typst/build.sh                     # all profiles and languages, into typst/out/
typst/build.sh dev de              # one profile, one language
REFERENCES=false typst/build.sh    # website copy, into typst/out-web/
```

PDF names: `Dimonte - Curriculum Vitae.pdf` (EN), `Dimonte - Lebenslauf.pdf` (DE),
`Dimonte - CV.pdf` (IT).

How to edit the content: see [typst/README.md](typst/README.md).

## Encrypted files

The references' names and phone numbers are encrypted with [git-crypt](https://github.com/AGWA/git-crypt):
`typst/data/references.csv`, `typst/cv.pdf` and everything in `typst/out/` (the list is in
[.gitattributes](.gitattributes)). After cloning, unlock them with:

```
git-crypt unlock /path/to/cv.key
```

Without the key these files are unreadable binary: the default build (with references) fails, but
the website copy (`REFERENCES=false typst/build.sh`) still builds, as it never reads `references.csv`.
