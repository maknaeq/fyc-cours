#!/usr/bin/env python3
"""Découpe un chapitre en fichiers Markdown courts, un par séquence de cours.

Appelé par scripts/build.sh (FYC-132, retour du mentor séance 3 : plusieurs
documents plutôt qu'un seul de 34 pages).

    scripts/decouper.py cours/02-construire-un-agent /tmp/parties

Écrit dans le dossier de sortie, pour chaque partie, `<nom>.md` avec un en-tête
YAML (title, subtitle) puis le contenu, et affiche un nom par ligne, dans l'ordre
de lecture. Ne produit rien si le `cours.md` du chapitre a moins de deux
sections numérotées de niveau 2 (chapitre 00, chapitres pas encore écrits).

Règles :
  - une section numérotée `## N. Titre` de `cours.md` devient la partie « Chapitre <chapitre>, étape <N> » ;
    ce qui précède la première section (titre du chapitre, encadré de durée et
    d'objectifs) est placé en tête de la première partie ;
  - les titres de niveau 3 et plus remontent d'un niveau dans chaque partie ;
  - fil-rouge.md, exercices.md, cas-pratique.md, test-final.md et qcm.md (sauf
    s'il est exclu du build) font un document chacun ;
  - la rubrique « Ressources » du README fait un document si elle contient
    autre chose que des commentaires.
Les lignes d'un bloc de code (``` ) ne sont jamais prises pour des titres.
Variables d'environnement lues : COURSE_TITLE (sous-titre), BUILD_EXCLUDE
(fichiers « chapitre/fichier » à ne pas exporter, séparés par des espaces).
"""
import os
import re
import sys
import unicodedata
from pathlib import Path

AUTRES = [
    ("fil-rouge.md", "fil-rouge", "Fil rouge"),
    ("exercices.md", "exercices", "Exercices"),
    ("cas-pratique.md", "cas-pratique", "Cas pratique"),
    ("qcm.md", "qcm", "QCM"),
    ("test-final.md", "test-final", "Test final"),
]


def slug(texte: str, maxi: int = 40) -> str:
    texte = re.split(r"[?:,]", texte)[0]  # « Workflow ou agent ? La boucle… » : le début suffit
    texte = unicodedata.normalize("NFKD", texte).encode("ascii", "ignore").decode()
    texte = re.sub(r"[^a-z0-9]+", "-", texte.lower()).strip("-")
    mots = texte.split("-")
    sortie = ""
    for m in mots:
        if len(sortie) + len(m) + 1 > maxi:
            break
        sortie = f"{sortie}-{m}" if sortie else m
    return sortie


def lignes_hors_code(lignes):
    """Itère (ligne, dans_un_bloc_de_code)."""
    dans = False
    for ligne in lignes:
        if ligne.lstrip().startswith("```"):
            yield ligne, True
            dans = not dans
        else:
            yield ligne, dans


def remonter(lignes):
    """Remonte d'un niveau les titres (### devient ##), hors blocs de code."""
    out = []
    for ligne, code in lignes_hors_code(lignes):
        if not code and re.match(r"#{2,6} ", ligne):
            ligne = ligne[1:]
        out.append(ligne)
    return out


def en_tete(titre: str, sous_titre: str) -> str:
    esc = lambda s: s.replace('"', '\\"')
    return f'---\ntitle: "{esc(titre)}"\nsubtitle: "{esc(sous_titre)}"\n---\n\n'


def titre_h1(texte: str, defaut: str) -> str:
    m = re.search(r"^# (.+)$", texte, flags=re.M)
    return m.group(1).strip() if m else defaut


def sans_h1(texte: str) -> str:
    return re.sub(r"^# .+\n", "", texte, count=1, flags=re.M).lstrip("\n")


def ressources(readme: Path) -> str:
    """Corps de la rubrique « Ressources » du README, sans les commentaires."""
    texte = readme.read_text(encoding="utf-8")
    m = re.search(r"^## Ressources\s*\n(.*?)(?=^## |\Z)", texte, flags=re.S | re.M)
    if not m:
        return ""
    corps = re.sub(r"<!--.*?-->", "", m.group(1), flags=re.S).strip()
    return corps


def main() -> int:
    if len(sys.argv) != 3:
        print(__doc__, file=sys.stderr)
        return 2
    chap, dest = Path(sys.argv[1]), Path(sys.argv[2])
    cours = chap / "cours.md"
    if not cours.exists():
        return 0
    num = chap.name[:2]
    n_chap = int(num)
    sous_titre = os.environ.get("COURSE_TITLE", "")

    lignes = cours.read_text(encoding="utf-8").splitlines()
    debuts = [i for i, (l, code) in enumerate(lignes_hors_code(lignes))
              if not code and re.match(r"## \d+\. \S", l)]
    if len(debuts) < 2:
        return 0
    dest.mkdir(parents=True, exist_ok=True)

    noms = []
    avant = lignes[:debuts[0]]
    # Le H1 du chapitre est retiré : le titre de chaque partie vient de l'en-tête.
    avant = [l for l in avant if not l.startswith("# ")]
    for k, debut in enumerate(debuts):
        fin = debuts[k + 1] if k + 1 < len(debuts) else len(lignes)
        corps = lignes[debut:fin]
        titre_section = re.sub(r"^## (\d+\.\s*)?", "", corps[0]).strip()
        n_sec = k + 1
        m = re.match(r"^## (\d+)\.", corps[0])
        if m:
            n_sec = int(m.group(1))
        contenu = ([*avant, ""] if k == 0 else []) + remonter(corps[1:])
        titre = f"Chapitre {n_chap}, étape {n_sec} : {titre_section}"
        nom = f"{num}-s{n_chap}-{n_sec}-{slug(titre_section)}"
        (dest / f"{nom}.md").write_text(
            en_tete(titre, sous_titre) + "\n".join(contenu).strip("\n") + "\n",
            encoding="utf-8")
        noms.append(nom)

    for fichier, court, etiquette in AUTRES:
        src = chap / fichier
        if not src.exists():
            continue
        if f"{chap.name}/{fichier}" in os.environ.get("BUILD_EXCLUDE", "").split():
            continue
        texte = src.read_text(encoding="utf-8")
        titre = f"{titre_h1(texte, etiquette)} (chapitre {n_chap})"
        nom = f"{num}-{court}"
        (dest / f"{nom}.md").write_text(
            en_tete(titre, sous_titre) + sans_h1(texte).strip("\n") + "\n", encoding="utf-8")
        noms.append(nom)

    res = ressources(chap / "README.md") if (chap / "README.md").exists() else ""
    if res:
        nom = f"{num}-ressources"
        (dest / f"{nom}.md").write_text(
            en_tete(f"Ressources (chapitre {n_chap})", sous_titre) + res + "\n", encoding="utf-8")
        noms.append(nom)

    # build.sh lit cette liste ligne par ligne : sous Windows, Python écrirait
    # des fins de ligne CRLF, et le \r resterait collé au nom du fichier.
    sys.stdout.reconfigure(newline="\n")
    print("\n".join(noms))
    return 0


if __name__ == "__main__":
    sys.exit(main())
