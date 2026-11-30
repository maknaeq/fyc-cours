#!/usr/bin/env bash
# Exporte les fichiers Markdown du cours et des livrables en docx via pandoc.
#
# Usage :
#   scripts/build.sh                     tout (cours/ et livrables/)
#   scripts/build.sh cours/01-intro      un chapitre (fichiers concaténés)
#   scripts/build.sh livrables/x.md      un fichier
#
# La mise en page vient de charte/reference.docx.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REF="$ROOT/charte/reference.docx"
OUT="$ROOT/build"
mkdir -p "$OUT"

if ! command -v pandoc >/dev/null 2>&1; then
  echo "pandoc introuvable. Installation : https://pandoc.org/installing.html (macOS : brew install pandoc)" >&2
  exit 1
fi

if [[ ! -f "$REF" ]]; then
  echo "charte/reference.docx manquant. Générer un défaut avec : scripts/init-reference.sh" >&2
  exit 1
fi

PANDOC_OPTS=(
  --from markdown+smart
  --to docx
  --reference-doc "$REF"
  --resource-path "$ROOT"
  --lua-filter "$ROOT/scripts/docx.lua"
  --metadata lang=fr-FR
  # Sommaire (niveaux 1 et 2) écrit par le filtre, déjà rempli : celui de
  # --toc reste vide hors de Word (aperçu Drive, Google Docs).
  --metadata toc-title="Sommaire"
)

# Intitulé du cours, en sous-titre de la page de titre des chapitres.
COURSE_TITLE="$(sed -n 's/^title: *"\(.*\)"$/\1/p' "$ROOT/livrables/scenarisation.md" | head -1)"

# Ordre d'export et de comptage d'un chapitre : les fichiers connus dans
# l'ordre de lecture de l'apprenant, puis tout autre .md du dossier (ordre
# alphabétique). Les sous-dossiers (videos/, assets/) sont ignorés.
CHAPTER_ORDER=(accueil.md README.md positionnement.md installation.md cours.md fil-rouge.md exercices.md cas-pratique.md qcm.md test-final.md)

chapter_files() {
  local dir="$1" f known
  for f in "${CHAPTER_ORDER[@]}"; do
    [[ -f "$dir/$f" ]] && echo "$dir/$f"
  done
  for f in "$dir"/*.md; do
    [[ -f "$f" ]] || continue
    known=0
    for k in "${CHAPTER_ORDER[@]}"; do [[ "$(basename "$f")" == "$k" ]] && known=1; done
    [[ $known -eq 0 ]] && echo "$f"
  done
  return 0
}

# Retouches que pandoc ne prend pas dans reference.docx : pas de trait
# au-dessus des notes de bas de page (séparateurs vidés dans footnotes.xml).
postprocess() {
  python3 - "$1" <<'PY'
import sys, zipfile, shutil, os
path = sys.argv[1]
tmp = path + '.tmp'
empty = '<w:p><w:pPr><w:spacing w:before="0" w:after="0"/></w:pPr></w:p>'
with zipfile.ZipFile(path) as zin, zipfile.ZipFile(tmp, 'w', zipfile.ZIP_DEFLATED) as zout:
    for item in zin.infolist():
        data = zin.read(item.filename)
        if item.filename == 'word/footnotes.xml':
            x = data.decode('utf-8')
            for sep in ('<w:p><w:r><w:separator /></w:r></w:p>',
                        '<w:p><w:r><w:continuationSeparator /></w:r></w:p>'):
                x = x.replace(sep, empty)
            data = x.encode('utf-8')
        zout.writestr(item, data)
shutil.move(tmp, path)
PY
}

export_file() {
  local src="$1"
  local name
  name="$(basename "${src%.md}")"
  echo "→ $src"
  # Livrables : titres numérotés automatiquement (sauf ceux déjà numérotés à la main).
  pandoc "${PANDOC_OPTS[@]}" --number-sections "$src" -o "$OUT/$name.docx"
  postprocess "$OUT/$name.docx"
}

export_chapter() {
  local dir="$1"
  local name
  name="$(basename "$dir")"
  local files=()
  # Pas de mapfile : absent du bash 3.2 livré avec macOS.
  local f
  while IFS= read -r f; do files+=("$f"); done < <(chapter_files "$dir")
  if [[ ${#files[@]} -eq 0 ]]; then
    echo "  (aucun fichier md dans $dir)"
    return
  fi
  echo "→ $dir (${#files[@]} fichiers)"
  # Chapitres : les titres sont numérotés à la main (guide de style), pas de
  # --number-sections. Le filtre fait la page de titre à partir du README.
  local meta=(--metadata fyc-chapitre=true)
  [[ -n "$COURSE_TITLE" ]] && meta+=(--metadata subtitle="$COURSE_TITLE")
  pandoc "${PANDOC_OPTS[@]}" "${meta[@]}" --resource-path "$dir:$ROOT" "${files[@]}" -o "$OUT/$name.docx"
  postprocess "$OUT/$name.docx"
}

if [[ $# -eq 0 ]]; then
  for d in "$ROOT"/cours/*/; do
    [[ -d "$d" ]] && export_chapter "${d%/}"
  done
  for f in "$ROOT"/livrables/*.md; do
    [[ -f "$f" ]] && export_file "$f"
  done
else
  for target in "$@"; do
    target="${target%/}"
    if [[ -d "$target" ]]; then
      export_chapter "$target"
    elif [[ -f "$target" ]]; then
      export_file "$target"
    else
      echo "Cible introuvable : $target" >&2
      exit 1
    fi
  done
fi

echo "Sorties dans $OUT/"
