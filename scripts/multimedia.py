#!/usr/bin/env python3
"""Part de multimédia par chapitre (retour du mentor, séance 3, FYC-128).

Le mentor lit « 1/3 écrit, 1/3 vidéo » comme un tiers de multimédia par chapitre :
vidéo, image, graphique, schéma, tout ce qui n'est pas du texte.

Ce script compte, par chapitre, ce qui existe dans le dépôt :
  - les minutes de vidéo prévues (colonne « Durée cible » de livrables/budget-video.md) ;
  - les images et schémas insérés (`![légende](assets/...)`) ;
  - le texte écrit hors blocs de code, et le code (blocs ```), en signes.

Deux indicateurs, sans durée inventée pour une image :
  - « Vidéo / durée » : minutes de vidéo / durée apprenant du chapitre (README) ;
  - « Visuels / page » : images et schémas par page de 4 000 signes de texte.

Usage :
  scripts/multimedia.py                 # tableau Markdown
  scripts/multimedia.py --extra 00=4    # ajoute 4 min de vidéo prévues au chapitre 00
"""
import argparse
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAGE = 4000


def duree_chapitre(readme: Path) -> int:
    """Minutes de la ligne « Durée apprenant » (même lecture que stats.sh)."""
    for ligne in readme.read_text(encoding="utf-8").splitlines():
        if "durée apprenant" in ligne.lower():
            h = re.search(r"(\d+(?:[.,]\d+)?) ?h", ligne)
            m = re.search(r"(\d+) ?min", ligne)
            total = 0
            if h:
                total += round(float(h.group(1).replace(",", ".")) * 60)
            if m:
                total += int(m.group(1))
            return total
    return 0


def videos_prevues() -> dict:
    """Minutes de vidéo par chapitre, d'après le tableau du budget vidéo."""
    minutes = {}
    for ligne in (ROOT / "livrables" / "budget-video.md").read_text(encoding="utf-8").splitlines():
        cellules = [c.strip() for c in ligne.strip().strip("|").split("|")]
        if len(cellules) >= 8 and re.fullmatch(r"\d\d", cellules[0]):
            cible = re.search(r"(\d+) min", cellules[6])
            if cible:
                minutes.setdefault(cellules[0], [0, 0])
                minutes[cellules[0]][0] += int(cible.group(1))
                minutes[cellules[0]][1] += 1
    return minutes


def compter(chapitre: Path) -> dict:
    texte = code = images = 0
    for f in chapitre.glob("*.md"):
        if f.name == "README.md":
            continue
        contenu = f.read_text(encoding="utf-8")
        blocs = re.findall(r"```.*?```", contenu, flags=re.S)
        code += sum(len(b) for b in blocs)
        texte += len(contenu) - sum(len(b) for b in blocs)
        images += len(re.findall(r"!\[[^\]]*\]\([^)]+\)", contenu))
    return {"texte": texte, "code": code, "images": images}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--extra", action="append", default=[],
                    help="minutes de vidéo supplémentaires, ex. 00=4")
    args = ap.parse_args()
    extra = {}
    for e in args.extra:
        num, _, mn = e.partition("=")
        extra[num] = int(mn)

    videos = videos_prevues()
    print("| Chapitre | Durée (min) | Vidéos (nb) | Vidéo (min) | Images et schémas | Texte (signes) | Code (signes) | Vidéo / durée | Visuels / page |")
    print("|---|---|---|---|---|---|---|---|---|")
    tot_v = tot_d = 0
    for ch in sorted((ROOT / "cours").iterdir()):
        if not ch.is_dir():
            continue
        num = ch.name[:2]
        duree = duree_chapitre(ch / "README.md")
        c = compter(ch)
        nb, mn = 0, 0
        if num in videos:
            mn, nb = videos[num]
        if num in extra:
            mn += extra[num]
            nb += 1
        part = f"{100 * mn / duree:.0f} %" if duree else "n/a"
        pages = c["texte"] / PAGE
        par_page = f"{c['images'] / pages:.2f}" if pages >= 1 else "n/a"
        print(f"| {num} | {duree} | {nb} | {mn} | {c['images']} | {c['texte']} | {c['code']} | {part} | {par_page} |")
        tot_v += mn
        tot_d += duree
    print(f"| Total | {tot_d} | | {tot_v} | | | | {100 * tot_v / tot_d:.0f} % | |")
    return 0


if __name__ == "__main__":
    sys.exit(main())
