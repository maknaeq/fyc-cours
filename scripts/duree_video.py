#!/usr/bin/env python3
"""Estime la durée montée d'une vidéo à partir de son script.

Le débit vient des vidéos déjà tournées (scripts/durees-videos.csv), pas d'une
valeur théorique : durée = mots parlés / débit de l'intervenant + pauses écrites
entre crochets. Le débit est celui de la vidéo montée, blancs et reprises coupés.

Un intervenant qui a moins de 3 vidéos mesurées prend le débit du groupe.
La fourchette va du débit le plus rapide au plus lent déjà mesuré.

Usage :
  scripts/duree_video.py cours/.../videos/x.md ...   # estimation
  scripts/duree_video.py --intervenant Erwin x.md    # si l'en-tête ne le dit pas
  scripts/duree_video.py --debits                    # débits mesurés
  scripts/duree_video.py --verifier                  # écart sur les vidéos tournées

Recaler : ajouter une ligne au CSV à chaque vidéo montée, avec la durée du
fichier déposé dans le Drive (dossier « Vidéos »).
"""
import argparse
import csv
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MESURES = ROOT / "scripts" / "durees-videos.csv"
MINIMUM = 3


def analyser(texte: str) -> tuple:
    """(mots parlés, secondes de pause) de la section « ## Script »."""
    m = re.search(r"^## Script\s*$(.*?)(?=^## |\Z)", texte, re.M | re.S)
    if not m:
        raise ValueError("pas de section « ## Script »")
    corps = re.sub(r"```.*?```|<!--.*?-->", "", m[1], flags=re.S)
    pauses = 0
    for crochet in re.findall(r"\[[^\]]*\]", corps):
        if re.search(r"pause|silence", crochet, re.I):
            pauses += sum(int(s) for s in re.findall(r"(\d+) secondes?", crochet))
    corps = re.sub(r"\[[^\]]*\]", "", corps)
    lignes = [l for l in corps.splitlines() if not l.lstrip().startswith(("#", "|"))]
    return len(re.findall(r"\w[\w’'-]*", "\n".join(lignes))), pauses


def secondes(duree: str) -> int:
    minutes, sec = duree.split(":")
    return int(minutes) * 60 + int(sec)


def afficher(s: float) -> str:
    return f"{round(s) // 60}:{round(s) % 60:02d}"


def charger() -> list:
    mesures = []
    with MESURES.open(encoding="utf-8") as f:
        for l in csv.DictReader(f):
            mots, pauses = analyser((ROOT / l["script"]).read_text(encoding="utf-8"))
            mesures.append({"script": l["script"], "intervenant": l["intervenant"],
                            "mots": mots, "pauses": pauses, "duree": secondes(l["duree"])})
    return mesures


def debits(mesures: list, intervenant: str) -> tuple:
    """(débit moyen, plus lent, plus rapide, base) en mots par minute."""
    siennes = [m for m in mesures if m["intervenant"] == intervenant]
    assez = len(siennes) >= MINIMUM
    base, retenues = (intervenant, siennes) if assez else ("groupe", mesures)
    un = [60 * m["mots"] / (m["duree"] - m["pauses"]) for m in retenues]
    moyen = 60 * sum(m["mots"] for m in retenues) / sum(m["duree"] - m["pauses"] for m in retenues)
    return moyen, min(un), max(un), base


def estimer(mots: int, pauses: int, d: tuple) -> tuple:
    """(estimation, bas, haut) en secondes."""
    return tuple(60 * mots / v + pauses for v in (d[0], d[2], d[1]))


def trouver_intervenant(texte: str, mesures: list) -> str:
    ligne = re.search(r"^- Intervenant : (.*)$", texte, re.M)
    for nom in {m["intervenant"] for m in mesures}:
        if ligne and nom in ligne[1]:
            return nom
    return ""


def main() -> int:
    ap = argparse.ArgumentParser(description="Estime la durée montée d'une vidéo.")
    ap.add_argument("scripts", nargs="*", type=Path)
    ap.add_argument("--intervenant", default="")
    ap.add_argument("--debits", action="store_true")
    ap.add_argument("--verifier", action="store_true")
    a = ap.parse_args()
    if not (a.scripts or a.debits or a.verifier):
        ap.error("donner un script, --debits ou --verifier")
    mesures = charger()

    if a.debits:
        for nom in sorted({m["intervenant"] for m in mesures}) + ["groupe"]:
            nb = len(mesures) if nom == "groupe" else sum(m["intervenant"] == nom for m in mesures)
            moyen, lent, rapide, base = debits(mesures, nom)
            note = " (débit du groupe, trop peu de vidéos)" if base != nom else ""
            print(f"{nom} : {moyen:.0f} mots/min, de {lent:.0f} à {rapide:.0f}, {nb} vidéo(s){note}")

    if a.verifier:
        ecarts = []
        for m in mesures:  # chaque vidéo est estimée sans sa propre mesure
            reste = [x for x in mesures if x is not m]
            e = estimer(m["mots"], m["pauses"], debits(reste, m["intervenant"]))[0]
            ecart = 100 * (e - m["duree"]) / m["duree"]
            ecarts.append(abs(ecart))
            print(f"{Path(m['script']).stem} : réel {afficher(m['duree'])}, "
                  f"estimé {afficher(e)} ({ecart:+.0f} %)")
        print(f"Écart moyen : {sum(ecarts) / len(ecarts):.0f} %, maximum : {max(ecarts):.0f} %")

    for f in a.scripts:
        texte = f.read_text(encoding="utf-8")
        try:
            mots, pauses = analyser(texte)
        except ValueError as err:
            print(f"{f} : {err}", file=sys.stderr)
            return 1
        d = debits(mesures, a.intervenant or trouver_intervenant(texte, mesures))
        e, bas, haut = estimer(mots, pauses, d)
        print(f"{f.stem} : environ {afficher(e)} (de {afficher(bas)} à {afficher(haut)}), "
              f"{mots} mots à {d[0]:.0f} mots/min ({d[3]}), {pauses} s de pause")
    return 0


if __name__ == "__main__":
    sys.exit(main())
