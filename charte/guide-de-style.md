# Guide de style

Conventions d'écriture du cours. La mise en page Word vient de `reference.docx`,
ce guide couvre le fond et la structure Markdown.

## Charte graphique

Décidée le 08/09/2026 avec la page « Charte FYC », reportée dans `reference.docx`.
Accent passé du bleu pétrole au violet foncé et police passée d'Arial à Calibri le
29/11/2026. La structure (page de
titre, sauts de page, numérotation) vient du filtre `scripts/docx.lua`.

| Élément | Valeur |
|---|---|
| Police titres et corps | Calibri, corps 11 pt, interligne 1,4 ; paragraphes de texte justifiés, titres, listes, tableaux et page de titre alignés à gauche |
| Police code | Consolas (présente dans Word) |
| Titres | Noir `#111111`, gras, numérotés, sans capitales, sans filet |
| Accent | Violet foncé `#4B2C6F` : liens, sous-titre, filet gauche des citations et du code |
| Tableaux | Bordures `#999999`, en-tête fond `#EFEFEF` en gras, lignes alternées `#F4F1F8`, texte 9 pt, ligne d'en-tête répétée à chaque page |
| Page de titre | Alignée à gauche, sans bandeau ni filet, centrée verticalement ; titre 24 pt (« Chapitre 1 : … » pour un chapitre), sous-titre violet ; sommaire déjà rempli sur la page suivante |
| Code | Consolas 9 pt sur fond `#F4F1F8`, code en ligne `#3B2556` |
| Page | A4, marges 2,5 cm ; en-tête : titre du document, sans filet ; pied : « page / total » ; rien sur la page de titre |
| Découpage | Sommaire sur sa propre page ; dans un chapitre, chaque fichier (cours, fil rouge, exercices, QCM) commence sur une nouvelle page |
| Logos | `charte/logos/` (à ajouter) |

Pour changer une valeur : rouvrir la page Charte FYC, enregistrer, puis
reporter dans `reference.docx` (styles Word) et ici.

## Structure d'un fichier `cours.md`

```markdown
# Chapitre N : Titre

> Durée estimée : X min · Objectifs : ...

## 1. Section
### 1.1 Sous-section
```

- Un seul `#` (titre de niveau 1) par fichier.
- Le chapitre se termine par une section `## Pour aller plus loin` : 3 à 6
  liens commentés (documentation officielle d'abord, puis article, vidéo ou
  talk), chacun avec une ligne qui dit ce que l'apprenant y trouvera.

### Déroulé d'une section

Chaque section (`## N.` ou `### N.M`) porte **une seule notion nouvelle** et
suit ce déroulé. On n'écrit pas les étapes comme intitulés : c'est la
progression du texte.

1. **Le problème concret** (3 à 6 lignes) : une situation que l'apprenant
   reconnaît, qui se termine par la question à laquelle la section répond.
   On n'ouvre jamais sur « Dans cette section, nous allons voir ».
2. **L'explication** : une idée par paragraphe, le terme en **gras** à sa
   première apparition. Une analogie est suivie de sa limite.
3. **L'exemple travaillé** : 20 à 40 lignes de code au plus, découpées en
   étapes commentées, avec ce que l'exécution affiche.
4. **Le piège fréquent** : « On voit souvent… Le problème, c'est que…
   À la place… ».
5. **Le mini-exercice** (2 à 5 min) : une question ou un petit code à
   compléter, réponse juste après (bloc `> **Réponse :** …`).
6. **Le récap** : trois règles d'action au plus, puis une phrase vers la
   suite.

Ce qu'on reporte, on le dit : « on y revient en séance 4 ». Ce qui n'est pas
réglé dans le domaine (injection de prompt, IA juge), on le dit aussi.
- Les titres de niveau 2 sont numérotés à la main (`## 1.`, `## 2.`) pour
  garder la numérotation cohérente entre Markdown et docx.
- Pas de titre de niveau 4 ou plus.

## Écriture

- Vouvoiement de l'apprenant, ton direct et concret.
- Phrases courtes. Un paragraphe = une idée.
- Chaque notion nouvelle est définie à sa première apparition, en **gras**.
- Les termes techniques anglais sont en _italique_ à la première occurrence,
  avec une traduction ou explication.
- Les exemples de code ont un langage déclaré : ```` ```python ````.
- Les schémas sont dans `assets/` du chapitre, référencés avec une légende :
  `![Légende du schéma](assets/nom.png)`.

## Ressources externes et renvois

Le cours suppose des connaissances que l'apprenant n'a pas forcément
(demande du mentor, séance 2). Chaque notion extérieure qu'on manipule sans
l'enseigner renvoie vers une ressource qu'il peut consulter s'il ne la
connaît pas. Deux endroits, qui ne se remplacent pas :

- **La rubrique « Ressources » du `README.md` du chapitre** : une ligne par
  notion extérieure manipulée dans le chapitre, au format ci-dessous. Elle
  sert avant ou pendant le chapitre.
- **Le renvoi en ligne**, dans un support ou un énoncé de TP, à la première
  occurrence de la notion, à l'étape qui la manipule : « Si vous ne connaissez
  pas le routeur de Laravel : [Routing, Laravel 13.x](https://laravel.com/docs/13.x/routing). »
  Une seule fois par notion et par document.

La section `## Pour aller plus loin` de `cours.md` reste à part : elle sert
après le chapitre, pour approfondir (3 à 6 liens commentés), pas pour
rattraper un pré-requis.

Format de la rubrique du `README.md` :

```markdown
## Ressources

| Notion | Ressource officielle | À consulter si… |
|--------|----------------------|-----------------|
| Routage Laravel | [Routing, Laravel 13.x](https://laravel.com/docs/13.x/routing) | vous n'avez jamais déclaré une route |
```

Règles :

- Documentation officielle d'abord, à la version utilisée par le cours. À
  défaut, un article ou une vidéo gratuits, sans compte.
- On renvoie, on ne recopie pas (limite des 15 % de contenu reproduit).
- Chaque ressource citée remonte dans `livrables/bibliographie.md`
  (catégorie « Documentation technique », balise `[Sx.y]` de la séquence,
  date de consultation).
- Une notion enseignée dans le chapitre n'a pas de ligne : elle est
  définie dans le texte.

## Renvois entre documents du cours

L'apprenant ouvre des fichiers, pas des séquences. Dans le Markdown, on écrit
le code de la séquence (« vu en S3.1 », « section 1.6 de S2.1 ») ou un lien vers
le fichier (`[exercice 1](exercices.md)`). L'export le remplace par le nom du
document livré : « ETAPE 1 - Le contrat d'outil.docx », avec son dossier
(« Chapitre 2 / … ») quand il est dans un autre chapitre.

- Les noms livrés sont dans `scripts/noms-livres.tsv`. On ne les écrit jamais à
  la main dans un support.
- Une section d'un autre document se cite avec sa séquence. « Section 1.6 » seul
  désigne une section du document ouvert.
- Un chapitre entier se cite « chapitre 3 », jamais « séance 3 » ni
  « chapitre 03 ».

## Exercices et QCM

Format d'un exercice (`exercices.md`) :

```markdown
## Exercice N : Titre

**Objectif :** ...
**Durée :** X min

### Énoncé
...

### Indices
1. (facultatif, du plus léger au plus direct)

### Corrigé
...
```

Le corrigé explique la démarche, pas seulement le résultat, et cite les
erreurs les plus probables.

Dans le Markdown, le corrigé reste sous son exercice. À l'export, le docx du
chapitre ne garde qu'un renvoi à sa place, et les énoncés avec leurs corrigés
sortent dans un document à part, `NN-exercices-corrige.docx`, pour que
l'apprenant ne voie pas la réponse en lisant. Les réponses des mini-exercices
du support (`> **Réponse :** …`) restent dans le chapitre.

Format d'une question (`qcm.md`) :

```markdown
## Question N

Énoncé de la question ?

- [ ] Réponse A
- [x] Réponse B (bonne réponse)
- [ ] Réponse C
- [ ] Réponse D

**Explications :**

- A : pourquoi c'est faux (quelle erreur de raisonnement y mène).
- B : pourquoi c'est juste.
- C : …
- D : …
```

Règles d'une question : un seul objectif testé, ancré dans une situation
concrète ; les mauvaises réponses viennent d'erreurs réelles et sont
plausibles ; pas de « toutes / aucune des réponses », pas d'indice par la
longueur ou la formulation ; la position de la bonne réponse varie. Le test
de positionnement ajoute une option « Je ne sais pas » et n'est pas noté.

## Énoncé de TP

Le cours suit un enchaînement : le support présente la notion (texte, schéma,
vidéo), puis le TP la fait appliquer, puis l'énoncé dit ce qu'on attendait
comme résultat. L'apprenant sait ainsi, à chaque étape, s'il a réussi sans
attendre le corrigé (retour du mentor, séance 3). Plan d'un énoncé de TP
(`TP-Sx-enonce.md`, dépôt du TP) :

```markdown
# TP Sx.y : Titre

## Le contexte
## Avant de commencer
Ce qu'il faut avoir lu ou fait, avec renvoi aux sections du support (rappel des
notions utilisées, une ligne par notion).
## Règles du jeu
## Ce qui vous est fourni
## Déroulé
### Étape 1 : verbe d'action (N min)
Consigne numérotée, puis **Résultat attendu** : la commande à lancer et ce
qu'elle doit afficher.
## Ce qui est évalué
## Si vous avez fini en avance
```

Règles du **Résultat attendu** :

- Un résultat attendu par étape qui produit quelque chose d'observable (sortie
  de commande, test qui passe, ligne de log, capture). Une étape de lecture ou
  de réflexion n'en a pas.
- Le résultat vient d'une exécution réelle, relevée sur le corrigé. Un résultat
  qui dépend du modèle (texte généré, ordre des résultats) se donne comme une
  forme (« une réponse qui cite la note 11 »), pas comme un texte exact.
- Une étape peut échouer avant de réussir : l'énoncé dit alors ce qu'on voit
  quand ça échoue (« le test est rouge avec ce message »), pour que l'apprenant
  vérifie qu'il est au bon endroit.
- Le chiffre ou la sortie donnée en exemple est marqué comme un exemple s'il
  change d'une machine à l'autre (durées, identifiants).

## Sources et citations

- Toute reprise de contenu externe est citée : `(Auteur, année)` dans le texte
  et entrée complète dans `livrables/bibliographie.md`.
- Limite : 15 % de contenu reproduit sur l'ensemble du cours.
- Format des références : voir `ressources/normes-bibliographie.pdf`.

## Vidéos

Un fichier par vidéo dans `cours/NN-slug/videos/` :

```markdown
# Vidéo : Titre

- Durée estimée : environ X:XX (`scripts/duree_video.py`, max 8 min)
- Intervenant : ...
- Format : face caméra / screencast / live-coding

## Script
...

## Plan de montage
...
```

Les sous-titres (`.srt` ou `.vtt`) sont dans le même dossier.
