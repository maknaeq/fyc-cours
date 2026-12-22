---
name: schema
description: Dessine les schémas du cours dans la DA des vidéos (flux et séquence), à partir d'un JSON, et remplace les rendus Mermaid. À utiliser pour créer, modifier ou refaire un schéma.
---

# Schémas du cours

Un schéma = un fichier `cours/NN-slug/assets/<nom>.schema.json`, rendu en
`<nom>.png` à côté. Ne pas retoucher le PNG à la main, ne pas passer par
Mermaid.

## Rendre

```bash
cd .claude/skills/schema && npm install     # une fois
node render.mjs ../../../cours/NN-slug/assets/<nom>.schema.json
```

Variables facultatives : `CHROME` (chemin d'un Chrome installé),
`SCHEMA_NO_SANDBOX=1` (serveur Linux sans bac à sable).

Le script signale les boîtes ou étiquettes superposées, les flèches qui
traversent une boîte et le texte hors cadre (code de sortie 1). Corriger, puis
**regarder l'image**.

## La DA

Reprise de `fyc-studio` (`render/kit/kit.css`, `brand/brand.md`). Si la DA des
vidéos change, reporter le changement dans `render.mjs`.

- Instrument Sans pour le texte, IBM Plex Mono pour le code et les numéros.
- Fond `#FDFDFC`, boîtes blanches, encre `#21201C`, texte courant `#63635E`,
  filets `#DAD9D6`. Aucun arrondi, aucune ombre, pas de dégradé.
- Une seule couleur : le violet `#4B2C6F`. Pas de vert, de rouge ni d'orange :
  la différence passe par le texte, le trait tireté ou le style.

## Simple d'abord

Un schéma fait comprendre **une** notion en quelques secondes. Le détail reste
dans le texte.

- 3 à 7 boîtes, 4 flèches environ.
- Notion complexe : la découper en plusieurs schémas, un par idée, chacun placé
  près du paragraphe qui l'explique.
- Titres de groupe nominaux (« Conditions d'arrêt », pas « La boucle s'arrête »).
- Un titre par boîte, 2 à 5 mots en plus au besoin. Pas de phrase, pas de code.
- Pas d'arbre de décision : montrer le mouvement et les issues.

## Images et logos

- `logo` : marque d'un outil (slug simple-icons : `laravel`, `postgresql`,
  `ollama`, `spring`, `docker`…), dans sa couleur d'origine. Seulement pour un
  outil que le cours nomme à cet endroit.
- `icon` : pictogramme lucide (`user`, `brain`, `database`, `shield-check`,
  `file-text`, `hand`…) pour ce qui n'est pas une marque.
- `icon_left: true` place l'image à gauche du texte (flux verticaux).

Chaque boîte qui désigne un acteur, un outil ou une issue porte une image.

## Choisir la forme

Partir de ce que l'apprenant doit retenir, pas du type Mermaid d'origine. Pour
un échange entre acteurs, préférer une scène (acteurs côte à côte, flèches
numérotées, `height` pour les agrandir) à un diagramme de séquence. Montrer un
exemple réel du cours (nom d'outil, message) dans le `code` d'une flèche.

## Styles d'une boîte

- aucun : le cas courant.
- `ink` (fond encre) : l'acteur à distinguer, en général le modèle.
- `accent` (filet violet) : ce qu'il faut retenir (sorties, défense, fuite).
- `ghost` (tireté) : facultatif, hors application.

4 boîtes `accent` au plus, une seule boîte `ink`. Pas de légende de couleurs.

## Format

Commun : `kind` (`flow` ou `sequence`), `width` (1050 par défaut pour un
document), `margin`.

**flow** : une grille.

- `cols` : largeurs relatives des colonnes ; `gap_x`, `gap_y`, `row_gaps`
  (`{"2": 90}`), `margin_left` (place pour une flèche de retour).
- `nodes` : `id`, `col`, `row`, `title`, `text`, `code`, `tag` (numéro `01`),
  `style`, `span`, `width`, `height`, `align: "left"`, `logo`, `icon`.
- `edges` : `from`, `to`, `from_side` / `to_side` (`top`, `bottom`, `left`,
  `right`), `label`, `num`, `code`, `label_seg`, `dx`, `dy`, `out` (écart d'une boucle qui
  repart du même côté), `dashed`, `accent` (le chemin à suivre).
- `groups` : `label`, `nodes: [ids]`, `pad`, `id` (pour y mener une flèche).

**sequence** :

- `actors` : `id`, `name`, `style`.
- `messages` : `{from, to, text, num, accent, dashed}` ou
  `{note, on, style, width}`. `num` seulement si le texte du cours numérote
  les mêmes étapes.

Exemples : `cours/02-construire-un-agent/assets/*.schema.json`.

## Refaire un schéma Mermaid

1. Lire la source (`.mmd` ou `maquettes-schemas.md`) et le paragraphe du cours
   qui l'entoure. Mêmes noms, mêmes numéros, même sens des flèches : on change
   le dessin, pas le contenu.
2. Écrire le `.schema.json` sous le même nom que le PNG existant : le lien dans
   `cours.md` reste valable.
3. Vérifier la taille du texte : dans le docx, une image de 1050 px de large
   doit être insérée en `{width=100%}` ; en dessous de 13 cm le texte devient
   illisible.
4. Le schéma remplacé, supprimer son `.mmd`.
5. Un membre relit le schéma avant merge (règle du `CLAUDE.md`).
