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
CHAPTER_ORDER=(accueil.md README.md consigne-positionnement.md installation.md cours.md fil-rouge.md exercices.md cas-pratique.md qcm.md)

# Questionnaires exportés à part, hors du docx du chapitre, en deux versions :
# vierge et corrigé. Paires « fichier source:nom de sortie » (préfixé par NN) ;
# pas de tableau associatif, bash 3.2 sur macOS.
QUESTIONNAIRES=(positionnement.md:test-positionnement test-final.md:test-final)

# Fichiers gardés dans le dépôt mais retirés du docx de leur chapitre, en
# chemin « dossier du chapitre/fichier ». Les QCM des chapitres 01 et 02 sont
# passés dans un Microsoft Forms.
BUILD_EXCLUDE=(01-architecture-et-ia/qcm.md 02-construire-un-agent/qcm.md)

excluded() {
  local e
  for e in "${BUILD_EXCLUDE[@]}"; do
    [[ "$e" == "$1" ]] && return 0
  done
  return 1
}

questionnaire_name() {
  local q
  for q in "${QUESTIONNAIRES[@]}"; do
    [[ "${q%%:*}" == "$1" ]] && { echo "${q#*:}"; return 0; }
  done
  return 1
}

chapter_files() {
  local dir="$1" f known chap
  chap="$(basename "$dir")"
  for f in "${CHAPTER_ORDER[@]}"; do
    excluded "$chap/$f" && continue
    [[ -f "$dir/$f" ]] && echo "$dir/$f"
  done
  for f in "$dir"/*.md; do
    [[ -f "$f" ]] || continue
    excluded "$chap/$(basename "$f")" && continue
    known=0
    for k in "${CHAPTER_ORDER[@]}"; do [[ "$(basename "$f")" == "$k" ]] && known=1; done
    questionnaire_name "$(basename "$f")" >/dev/null && known=1
    [[ $known -eq 0 ]] && echo "$f"
  done
  return 0
}

# Retouches que pandoc ne prend pas dans reference.docx :
#   - pas de trait au-dessus des notes de bas de page (séparateurs vidés dans
#     footnotes.xml) ;
#   - tableaux sur toute la largeur du texte : pandoc calcule les colonnes
#     pour une page plus étroite que l'A4 de la charte, on les met à l'échelle ;
#   - le paragraphe qui annonce une liste reste sur la même page que son début.
postprocess() {
  python3 - "$1" <<'PY'
import sys, zipfile, shutil, os, re
path = sys.argv[1]
tmp = path + '.tmp'
empty = '<w:p><w:pPr><w:spacing w:before="0" w:after="0"/></w:pPr></w:p>'

def full_width_tables(x):
    sect = re.findall(r'<w:sectPr\b.*?</w:sectPr>', x, re.S)
    if not sect:
        return x
    page = re.search(r'<w:pgSz [^>]*w:w="(\d+)"', sect[-1])
    left = re.search(r'<w:pgMar [^>]*w:left="(\d+)"', sect[-1])
    right = re.search(r'<w:pgMar [^>]*w:right="(\d+)"', sect[-1])
    if not (page and left and right):
        return x
    text_width = int(page.group(1)) - int(left.group(1)) - int(right.group(1))

    def scale(grid):
        cols = [int(w) for w in re.findall(r'<w:gridCol w:w="(\d+)"', grid.group(0))]
        if not cols or sum(cols) == 0:
            return grid.group(0)
        new = [round(w * text_width / sum(cols)) for w in cols]
        new[-1] += text_width - sum(new)
        return '<w:tblGrid>' + ''.join('<w:gridCol w:w="%d" />' % w for w in new) + '</w:tblGrid>'

    return re.sub(r'<w:tblGrid>.*?</w:tblGrid>', scale, x, flags=re.S)

def keep_with_list(x):
    paras = list(re.finditer(r'<w:p>.*?</w:p>', x, re.S))
    out, last = [], 0
    for p, nxt in zip(paras, paras[1:]):
        if ('<w:numPr>' in p.group(0) or '<w:numPr>' not in nxt.group(0)
                or x[p.end():nxt.start()].strip() or '<w:keepNext' in p.group(0)):
            continue
        new = re.sub(r'(<w:pPr>\s*(?:<w:pStyle [^>]*/>)?)', r'\1<w:keepNext />', p.group(0), count=1)
        out += [x[last:p.start()], new]
        last = p.end()
    return ''.join(out) + x[last:]

with zipfile.ZipFile(path) as zin, zipfile.ZipFile(tmp, 'w', zipfile.ZIP_DEFLATED) as zout:
    for item in zin.infolist():
        data = zin.read(item.filename)
        if item.filename == 'word/footnotes.xml':
            x = data.decode('utf-8')
            for sep in ('<w:p><w:r><w:separator /></w:r></w:p>',
                        '<w:p><w:r><w:continuationSeparator /></w:r></w:p>'):
                x = x.replace(sep, empty)
            data = x.encode('utf-8')
        elif item.filename == 'word/document.xml':
            data = keep_with_list(full_width_tables(data.decode('utf-8'))).encode('utf-8')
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

export_questionnaire() {
  local src="$1"
  local base prefix
  base="$(questionnaire_name "$(basename "$src")")"
  prefix="$(basename "$(dirname "$src")" | cut -c1-2)"
  local meta=(--metadata fyc-num="$((10#$prefix))")
  [[ -n "$COURSE_TITLE" ]] && meta+=(--metadata subtitle="$COURSE_TITLE")
  echo "→ $src (vierge et corrigé)"
  pandoc "${PANDOC_OPTS[@]}" "${meta[@]}" --metadata fyc-questionnaire=vierge \
    "$src" -o "$OUT/$prefix-$base.docx"
  postprocess "$OUT/$prefix-$base.docx"
  pandoc "${PANDOC_OPTS[@]}" "${meta[@]}" --metadata fyc-questionnaire=corrige \
    "$src" -o "$OUT/$prefix-$base-corrige.docx"
  postprocess "$OUT/$prefix-$base-corrige.docx"
}

export_chapter_questionnaires() {
  local dir="$1" q
  for q in "${QUESTIONNAIRES[@]}"; do
    [[ -f "$dir/${q%%:*}" ]] && export_questionnaire "$dir/${q%%:*}"
  done
  return 0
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
  # Les sections « ### Corrigé » sont retirées : elles partent dans
  # NN-exercices-corrige.docx (export_chapter_corriges).
  local meta=(--metadata fyc-chapitre=true --metadata fyc-corriges=retires
    --metadata fyc-num="$((10#${name:0:2}))")
  [[ -n "$COURSE_TITLE" ]] && meta+=(--metadata subtitle="$COURSE_TITLE")
  pandoc "${PANDOC_OPTS[@]}" "${meta[@]}" --resource-path "$dir:$ROOT" "${files[@]}" -o "$OUT/$name.docx"
  postprocess "$OUT/$name.docx"
}

# Corrigés des exercices, à part pour que l'apprenant ne les voie pas en
# lisant le chapitre : les fichiers du chapitre qui ont une section
# « ### Corrigé », avec leurs énoncés.
export_chapter_corriges() {
  local dir="$1"
  local prefix files=() f
  prefix="$(basename "$dir" | cut -c1-2)"
  while IFS= read -r f; do
    grep -q '^### Corrigé' "$f" && files+=("$f")
  done < <(chapter_files "$dir")
  [[ ${#files[@]} -eq 0 ]] && return 0
  echo "→ $dir (corrigés des exercices)"
  local meta=(--metadata fyc-corriges=seuls --metadata fyc-num="$((10#$prefix))"
    --metadata title="Chapitre $((10#$prefix)) : corrigé des exercices")
  [[ -n "$COURSE_TITLE" ]] && meta+=(--metadata subtitle="$COURSE_TITLE")
  pandoc "${PANDOC_OPTS[@]}" "${meta[@]}" --resource-path "$dir:$ROOT" "${files[@]}" \
    -o "$OUT/$prefix-exercices-corrige.docx"
  postprocess "$OUT/$prefix-exercices-corrige.docx"
}

# Chapitre découpé (FYC-132, retour du mentor séance 3) : un document par
# séquence de cours, puis le fil rouge, les exercices, les QCM, les ressources,
# pour ne pas livrer un seul fichier de 30 pages. Le découpage est fait par
# scripts/decouper.py ; le docx du chapitre entier reste exporté.
export_chapter_parts() {
  local dir="$1" tmp name
  tmp="$(mktemp -d)"
  name="$(basename "$dir")"
  local meta=(--metadata fyc-corriges=retires --metadata fyc-num="$((10#${name:0:2}))")
  COURSE_TITLE="$COURSE_TITLE" BUILD_EXCLUDE="${BUILD_EXCLUDE[*]}" \
    python3 "$ROOT/scripts/decouper.py" "$dir" "$tmp" > "$tmp/liste.txt"
  if [[ -s "$tmp/liste.txt" ]]; then
    echo "→ $dir (découpé en $(wc -l < "$tmp/liste.txt" | tr -d ' ') documents)"
    while IFS= read -r name; do
      pandoc "${PANDOC_OPTS[@]}" "${meta[@]}" --resource-path "$dir:$ROOT" \
        "$tmp/$name.md" -o "$OUT/$name.docx"
      postprocess "$OUT/$name.docx"
    done < "$tmp/liste.txt"
  fi
  rm -rf "$tmp"
  return 0
}

if [[ $# -eq 0 ]]; then
  for d in "$ROOT"/cours/*/; do
    [[ -d "$d" ]] || continue
    export_chapter "${d%/}"
    export_chapter_parts "${d%/}"
    export_chapter_corriges "${d%/}"
    export_chapter_questionnaires "${d%/}"
  done
  for f in "$ROOT"/livrables/*.md; do
    [[ -f "$f" ]] && export_file "$f"
  done
else
  for target in "$@"; do
    target="${target%/}"
    if [[ -d "$target" ]]; then
      export_chapter "$target"
      export_chapter_parts "$target"
      export_chapter_corriges "$target"
      export_chapter_questionnaires "$target"
    elif [[ -f "$target" ]] && questionnaire_name "$(basename "$target")" >/dev/null; then
      export_questionnaire "$target"
    elif [[ -f "$target" ]]; then
      export_file "$target"
    else
      echo "Cible introuvable : $target" >&2
      exit 1
    fi
  done
fi

echo "Sorties dans $OUT/"
