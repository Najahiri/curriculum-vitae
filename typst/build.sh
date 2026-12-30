#!/usr/bin/env sh
# Builds every CV variant into out/<profile>/, one file per language:
#   out/data/Dimonte - Curriculum Vitae.pdf   (en)
#   out/data/Dimonte - Lebenslauf.pdf         (de)
#   out/data/Dimonte - CV.pdf                 (it)
#   out/dev/…, out/sci/…, out/ops/…           (same names)
#   out/rse/Dimonte - Curriculum Vitae.pdf    (en only)
#
# Usage:  ./build.sh                 all profiles and languages
#         ./build.sh "dev sci"       only some profiles
#         ./build.sh data de         only one variant
#         REFERENCES=false ./build.sh
#                                    copy for the website: references "on request",
#                                    built into out-web/<profile>/ instead of out/
#
# Environment (optional):
#   TYPST=/path/to/typst             compiler to use (default: typst)
#   FONTS=/path/to/fonts             font folder (default: Font, the bundled Funnel Sans)
#   REFERENCES=true|false            print the references' names and phone numbers (default: true)
set -e
cd "$(dirname "$0")"

TYPST="${TYPST:-typst}"
FONTS="${FONTS:-Font}"
REFERENCES="${REFERENCES:-true}"
PROFILES="${1:-data dev sci ops rse}"
LANGS="${2:-en de it}"

case "$REFERENCES" in
  true) OUT=out ;;
  false) OUT=out-web ;;
  *) echo "REFERENCES must be true or false, not: $REFERENCES" >&2; exit 1 ;;
esac

# File name of the CV in each language.
filename() {
  case "$1" in
    en) echo "Dimonte - Curriculum Vitae.pdf" ;;
    de) echo "Dimonte - Lebenslauf.pdf" ;;
    it) echo "Dimonte - CV.pdf" ;;
    *) echo "unknown language: $1 (use en, de or it)" >&2; return 1 ;;
  esac
}

for p in $PROFILES; do
  mkdir -p "$OUT/$p"
  for l in $LANGS; do
    if [ "$p" = rse ] && [ "$l" != en ]; then
      echo "skipped rse/$l (English only)"
      continue
    fi
    out="$OUT/$p/$(filename "$l")"
    "$TYPST" compile --font-path "$FONTS" --input profile="$p" --input lang="$l" \
      --input references="$REFERENCES" cv.typ "$out"
    echo "built $out"
  done
done
