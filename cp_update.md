# Add the "Web Hosting Infrastructure" entry and the GitHub link to the CV

## Goal

Two changes made on the website (repo `../daniele.dimonte.me`) are to be carried over to the **Typst** CV,
in English, German and Italian:

1. The Career page (`src/_data/career.yaml`, entry `id: webhosting`) now fills the gap between Silberrücken
   (ends 06.2025) and mylife Diabetescare (starts 02.2026) with an unpaid, independent project, framed
   professionally: building the hosting setup for several websites on Daniele's own Linux server.
2. Everywhere the website links to LinkedIn, it now also links to Daniele's GitHub profile,
   https://github.com/Najahiri.

Work only in `typst/`. Leave the LaTeX version (`Tex/`) alone: it is the original, no longer maintained.
Read `typst/README.md` first: it explains the CSV format, the profiles and the escaping rules.

## Facts (do not add others)

- Dates: `2025-06` to `2026-02`.
- Title: Web Hosting Infrastructure / Web-Hosting-Infrastruktur / Infrastruttura di web hosting.
- Place: Independent project / Eigenständiges Projekt / Progetto indipendente. No note line: Daniele asked
  to keep only "Independent project", without saying where the server is or that it was unpaid.
- What was done in that period:
  - hosting setup for several websites, on his own Linux server, next to services he already ran before
    (his website, his mail and Nextcloud: these are **not** part of this entry);
  - Apache as reverse proxy, one virtual host per site, TLS certificates from Let's Encrypt;
  - WordPress sites installed and maintained for other people and organisations;
  - his blog as a static 11ty site, deployed by webhook on every push;
  - Vaultwarden (password manager for him and his family) with Docker Compose.
- Tech: Debian, Apache, Let's Encrypt, WordPress, PHP, MariaDB, Docker Compose, 11ty, webhooks.
- Not part of this period: the Ansible rebuild of the server (it came later). Do not mention it here.

## Changes

### 1. `typst/data/jobs.csv`

Insert this row after the `mylife-ops` row and before `silberruecken` (rows print in file order):

```csv
webhosting,data dev sci,2025-06,2026-02,"Web Hosting Infrastructure","Web-Hosting-Infrastruktur","Infrastruttura di web hosting","Independent project","Eigenständiges Projekt","Progetto indipendente",,,,,,,"Debian, Apache, Let's Encrypt, WordPress, PHP, MariaDB, Docker Compose, 11ty, webhooks"
```

Profiles are `data dev sci`, not `ops`: the `ops` CV already shows this work in its Infrastructure Project
section (`projects.csv`, `infra`, 2020 – present), so a job row there would repeat it. Say so in your
summary to Daniele; if he wants it in `ops` too, change the tag to `all`.

### 2. `typst/data/job-points.csv`

Insert these rows after the last `mylife` row and before the first `silberruecken` row:

```csv
webhosting,data dev sci,"Designed and built the *hosting setup for several websites* on my own Linux server","Konzeption und Aufbau der *Hosting-Umgebung für mehrere Websites* auf meinem eigenen Linux-Server","Progettazione e realizzazione dell'*infrastruttura di hosting per diversi siti web* sul mio server Linux"
webhosting,data dev sci,"*Apache* reverse proxy with one virtual host per site and TLS certificates from *Let's Encrypt*","*Apache* als Reverse Proxy mit einem virtuellen Host pro Website und TLS-Zertifikaten von *Let's Encrypt*","*Apache* come reverse proxy, con un virtual host per sito e certificati TLS di *Let's Encrypt*"
webhosting,data dev sci,"Installed and maintained *WordPress sites* for other people and organisations; published my blog as a *static 11ty site*, deployed by webhook on every push","Installation und Betreuung von *WordPress-Websites* für andere Personen und Organisationen; mein Blog als *statische 11ty-Website*, bei jedem Push per Webhook bereitgestellt","Installazione e cura di *siti WordPress* per altre persone e organizzazioni; il mio blog come *sito statico 11ty*, con deploy via webhook a ogni push"
webhosting,data dev sci,"Added *Vaultwarden*, a self-hosted password manager, with *Docker Compose*","Ergänzung um *Vaultwarden*, einen selbst gehosteten Passwortmanager, mit *Docker Compose*","Aggiunta di *Vaultwarden*, un password manager self-hosted, con *Docker Compose*"
```

Keep the CSV valid: every row has exactly as many cells as the header; quote cells with commas.

### 3. GitHub link, next to LinkedIn

In every profile, add `github.com/Najahiri` wherever `linkedin.com/in/daniele-dimonte` is printed:

- `typst/cv.typ`, in `cfg`: add `github: "github.com/Najahiri",` after the `linkedin:` line.
- `typst/template.typ`, `header(cfg)`: in the `reach` list, add
  `link("https://" + cfg.github, cfg.github),` after the LinkedIn link.
- `typst/template.typ`, the cover page (the line
  `#link("https://" + cfg.website, cfg.website) · #link("https://www." + cfg.linkedin, cfg.linkedin)`):
  append ` · #link("https://" + cfg.github, cfg.github)`.

Note the prefix: the LinkedIn link is built as `https://www.` + value; GitHub must be `https://` + value
(no `www.`). The `reach` column gets one more line, so check the header still looks balanced against the
"about" column next to it.

### 4. Build and check

1. Before editing, build once (`typst/build.sh`) and note the page count of every PDF in `typst/out/`
   (e.g. with `pdfinfo`); after editing, build again.
2. In `data`, `dev` and `sci`, in all three languages, the entry appears between mylife Diabetescare and
   Silberrücken, dated 06.2025 – 02.2026, with "Independent project" (translated) as the place and the
   Tech line. Check the text with `pdftotext`, and look at one PDF page as an image.
3. The `ops` PDFs show no new job entry.
4. Every PDF (all four profiles, all three languages) shows `github.com/Najahiri` under the LinkedIn link
   in the header, and the link opens https://github.com/Najahiri. Also compile the cover variant once
   (`typst compile --input cover=true cv.typ <scratch path>.pdf`) and check its footer line.
5. No PDF gained a page. If one did, merge the first two bullets of the new entry or drop the Vaultwarden
   bullet, and build again.

Do not commit unless Daniele asks. Do not copy the PDFs into the website repo (`src/documents/`);
tell Daniele they need copying if he wants the website's PDFs updated.

## Related: report, do not change

While comparing, these points in the `ops` profile no longer match the website. Add them to the
"To align with the website" list in `README.md` and mention them to Daniele; do not edit the CSVs for them
unless he says so.

- `project-points.csv` (`infra`) lists the WordPress sites under Docker / Docker Compose. On the website and
  in the Ansible playbook they are native installs behind Apache; the Docker services are Vaultwarden,
  SilverBullet and Calibre-web.
- `projects.csv` (`infra`) says "a private machine with a fixed IP and a Linode VPS". The website now says
  "my own machine in Viterbo (Italy) with a fixed IP" and "a VPS at Akamai Cloud (formerly Linode)".
- The services server is now configuration as code with Ansible, public at
  https://github.com/Najahiri/ansible-infrastructure. The `ops` CV does not mention Ansible or Calibre-web.
