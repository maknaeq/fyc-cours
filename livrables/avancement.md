---
title: "Document d'avancement"
subtitle: "Projet FYC 2026-2027"
author: "Quentin Bauduin, Timothé Geoffroy, Kaan Topkaya, Erwin Gossin"
---

<!--
Format demandé par le mentor après la séance 1 : échéances, tâches réellement
terminées, blocages rencontrés, liens ou captures montrant l'avancement concret.
Une section par séance. La V1 (séance 1) est dans
livrables/archives/2026-07-08-avancement-s1.pdf.
-->

# Organisation

## Rôles

Répartition revue le 08/09/2026 après la décision d'un parcours unique Laravel
(FYC-13). Répartition initiale de la séance 1 en archive.

| Membre | Rôle | Périmètre |
|--------|------|-----------|
| Quentin Bauduin | Chef de projet, contenu transversal | Scénarisation, supports écrits communs, vidéos, suivi Linear, document d'avancement |
| Kaan Topkaya | TP Laravel | Briques de code, squelettes et corrigés des TP, dépôts de départ, bibliographie technique |
| Timothé Geoffroy | Fil rouge et comparaisons | Application fil rouge (type Notion avec agents), extraits Spring AI des comparaisons, publications scientifiques |
| Erwin Gossin | Environnement et infrastructure | Guide d'installation, Ollama, pgvector, Docker, CI, ressources par séquence |

## Organisation et suivi

- Gestion de projet : un jalon par séance avec le mentor, une tâche par
  chapitre et par livrable, chaque tâche assignée à un responsable avec une
  échéance.
- Suivi des tâches : Linear, [projet FYC](https://linear.app/fyc/project/fyc-cours-ia-and-architecture-web-838bc16885f9).
  L'avancement du projet y est calculé sur la durée apprenant des séquences
  terminées (voir « Calcul de l'avancement » ci-dessous).
- Chaque document et chaque support est relu par un autre membre du groupe
  avant d'être considéré comme terminé.

## Calcul de l'avancement

Règle appliquée depuis le 25/11/2026 (cadrage V2) :

- Le cours compte 20 séquences pour 900 minutes de durée apprenant (15 h,
  chapitre 00 compris). Chaque séquence est une issue Linear
  (`NN · Sx.y · …`) assignée à son responsable, avec sa durée en description.
- Le pourcentage d'avancement est la durée des séquences terminées divisée par
  900 minutes. Une séquence est terminée quand toutes ses ressources sont
  terminées, dépôts de TP compris.
- Le travail hors contenu apprenant (dépôts de TP, outillage, dépôt sur Teams,
  documents d'avancement, soutenance, relectures) porte le label `annexe`.
  Il ne compte pas dans le pourcentage du cours ; il compte pour l'avancement
  individuel et pour la note, qui suit Linear et la complexité des tâches.
- `scripts/avancement.py export.json` calcule le pourcentage, le détail par
  chapitre et, membre par membre, les minutes de séquences portées et les
  tâches `annexe` terminées et ouvertes. Il signale aussi une séquence terminée
  alors qu'une de ses ressources ne l'est pas.

Répartition des séquences à la mise en place de la règle (minutes apprenant) :

| Membre | Séquences portées | Minutes |
|--------|-------------------|---------|
| Quentin Bauduin | 00.1, 00.2, S1.1, S1.2, S5.3 | 210 |
| Kaan Topkaya | S1.3, S2.4, S3.4, S4.3 (les quatre TP) | 280 |
| Timothé Geoffroy | S2.1, S2.2, S3.2, S4.1, S4.2 | 210 |
| Erwin Gossin | 00.3, S2.3, S3.1, S3.3, S5.1, S5.2 | 200 |

Quentin porte en plus l'avancement, les relectures, les scripts et le montage
des vidéos ; les autres membres tournent les vidéos de leurs séquences.

# Séance 3 : 02/12/2026

**Attendu :** chapitres 00, 01 et 02 complets sur Teams (50 %).

## Questions à poser au mentor

Trois contraintes du document de présentation du projet
(`ressources/presentation-projet-fyc-26-27.pdf`) se lisent de plusieurs façons,
et la réponse décide de ce que nous coupons ou écrivons ensuite.

**1. Les 30 pages.** Le document demande « l'équivalent de 30 pages écrites
(1 page = 4 000 signes), 20 % autorisé sur illustrations, codes » (diapo 19).

- Les 30 pages sont-elles un plafond ou un ordre de grandeur ? Au 30/11, le
  support écrit des chapitres 00 à 02 fait environ 41 pages (mesure de
  `scripts/stats.sh`, 40,8 au 02/12) et les chapitres 03 à 05 ne sont pas écrits. Si c'est un
  plafond, nous coupons. Sinon, de combien peut-on dépasser ?
- Le code des TP et des dépôts, et les encadrés de code dans le support,
  comptent-ils dans les 30 pages, ou dans les 20 % ?

**2. Le tiers écrit et le tiers vidéo.** Le document dit « minimum 1/3 écrit,
1/3 vidéo » (diapo 17).

- Le tiers de quoi : de la durée apprenant, du nombre de supports, ou du volume
  produit ? Le même document demande environ 1 h 30 de vidéo (diapo 18) pour
  10 à 15 h de cours, soit 10 % de la durée. Si le tiers se mesure en durée,
  les deux consignes se contredisent. Quelle lecture retenez-vous ?

**3. Le 50 % de la séance 3.** Nous avons compris « chapitres 00, 01 et 02
complets sur Teams (50 %) ».

- Ces trois chapitres représentent 360 minutes sur 900, soit 40 % de la durée
  apprenant. Le 50 % se compte-t-il en durée apprenant, en nombre de chapitres
  ou en nombre de séquences ?

## Tâches terminées depuis la séance 2

Mise à jour le 02/12/2026 à midi (première version du 30/11), depuis Linear et les PR mergées. « Terminé » veut dire
mergé sur `main` ; la relecture croisée par un autre membre (FYC-62) vient
après et peut encore demander des corrections.

### Quentin Bauduin

| Tâche | Terminé le | Preuve |
|-------|------------|--------|
| Linear suit le plan : convention de titre, skill `/audit-plan` (FYC-65) | 21/11/2026 | https://github.com/maknaeq/fyc-cours/pull/19 |
| Document d'avancement séance 2 (FYC-21) | 21/11/2026 | https://github.com/maknaeq/fyc-cours/pull/16 |
| Cadrage de la trame V2 : 15 h, problématique, README, bibliographie, Linear réorganisé (FYC-96) | 25/11/2026 | https://github.com/maknaeq/fyc-cours/pull/23 |
| Outillage : règles de rédaction du prof, export complet (FYC-95) | 25/11/2026 | https://github.com/maknaeq/fyc-cours/pull/22 |
| Fil rouge aligné sur la trame V2 (FYC-126) | 25/11/2026 | https://github.com/maknaeq/fyc-cours/pull/24 |
| Rubrique « Ressources » : modèle de chapitre, chapitres 00 et 01 (FYC-33, FYC-34) | 26/11/2026 | https://github.com/maknaeq/fyc-cours/pull/31, https://github.com/maknaeq/fyc-cours/pull/33 |
| Budget vidéo : 15 vidéos, 86 min sur 90 (FYC-61) | 26/11/2026 | https://github.com/maknaeq/fyc-cours/pull/32 |
| Chapitre 01 : corrections de justesse et refonte pédagogique (FYC-102, FYC-103) | 26/11/2026 | https://github.com/maknaeq/fyc-cours/pull/34, https://github.com/maknaeq/fyc-cours/pull/35 |
| Chapitre 00 : page d'accueil, test de positionnement à 14 questions (FYC-44, FYC-117) | 26/11/2026 | https://github.com/maknaeq/fyc-cours/pull/37, https://github.com/maknaeq/fyc-cours/pull/36 |
| Scripts des trois vidéos du chapitre 01 (FYC-45, FYC-46, FYC-47), réécrits en voix continue | 26 et 30/11/2026 | https://github.com/maknaeq/fyc-cours/pull/38, https://github.com/maknaeq/fyc-cours/pull/39, https://github.com/maknaeq/fyc-cours/pull/40, https://github.com/maknaeq/fyc-cours/pull/45, https://github.com/maknaeq/fyc-cours/pull/59, https://github.com/maknaeq/fyc-cours/pull/60 |
| Relecture croisée : répartition en lots (FYC-62, première partie) | 30/11/2026 | https://github.com/maknaeq/fyc-cours/pull/42 |

Les séquences 00.1 et 00.2 (FYC-100, FYC-101) sont terminées. Les séquences
S1.1 et S1.2 (FYC-102, FYC-103) ne le sont pas : il reste à tourner, monter et
sous-titrer les trois vidéos.

### Kaan Topkaya

| Tâche | Terminé le | Preuve |
|-------|------------|--------|
| Dépôt de l'étude de cas S1.2 : appel d'IA dans un contrôleur, timeout réel (FYC-40) | 25/11/2026 | https://github.com/maknaeq/fyc-cours/pull/26, https://github.com/maknaeq/fyc-cours/pull/27 |
| Dépôt S1.3 : un port, trois adaptateurs (FYC-41) | 25/11/2026 | https://github.com/maknaeq/fyc-cours/pull/25 |
| Dépôt de départ du TP S2.4, fiche pas à pas (FYC-57) | 25/11/2026 | https://github.com/maknaeq/fyc-cours/pull/28, https://github.com/maknaeq/fyc-cours/pull/29 |
| Corrigé du TP S2.4 : fil rouge à l'état de fin de séance 2 (FYC-58) | 29/11/2026 | https://github.com/maknaeq/fyc-cours/pull/30 |
| Renvois vers la documentation dans les TP (FYC-35) | 29/11/2026 | https://github.com/maknaeq/fyc-cours/pull/46 |
| Script de la vidéo S1.3 : un port, deux fournisseurs (FYC-48, script seulement) | 02/12/2026 | https://github.com/maknaeq/fyc-cours/pull/66 |
| Squelette du contrat d'outil et extraits SDK et Spring AI (FYC-50) | 29/11/2026 | https://github.com/maknaeq/fyc-cours/pull/47 |
| Séquence S2.4 : TP « l'agent NoteFlow » (FYC-106) | 30/11/2026 | Séquence clôturée dans Linear |
| Charte graphique : accent violet foncé, Calibri, filtre docx (FYC-23) | 30/11/2026 | https://github.com/maknaeq/fyc-cours/pull/53 |
| Export docx : page de titre tirée du README | 30/11/2026 | https://github.com/maknaeq/fyc-cours/pull/55 |

### Timothé Geoffroy

| Tâche | Terminé le | Preuve |
|-------|------------|--------|
| Dépôts d'exemple : le même besoin métier en Laravel et en Spring (FYC-39) | 22/11/2026 | https://github.com/maknaeq/fyc-cours/pull/21 |
| Support écrit S2.1 : sortie structurée, contrat d'outil, tool calling (FYC-49) | 27/11/2026 | https://github.com/maknaeq/fyc-cours/pull/41 |
| Exercice S2.1 : classer une liste d'outils, avec corrigé (FYC-51) | 27/11/2026 | https://github.com/maknaeq/fyc-cours/pull/44 |
| Support écrit S2.2 : workflow ou agent, boucle, conditions d'arrêt (FYC-52) | 29/11/2026 | https://github.com/maknaeq/fyc-cours/pull/48 |
| Étude de cas S2.2 : une tâche en trois étapes, avec corrigé (FYC-53) | 29/11/2026 | https://github.com/maknaeq/fyc-cours/pull/49 |
| Vidéo S2.2 : la boucle d'agent dessinée pas à pas, script, tournage, montage et sous-titres (FYC-119) | 02/12/2026 | https://github.com/maknaeq/fyc-cours/pull/50 (script), vidéo montée |
| QCM du chapitre 02 (S2.1, S2.2, S2.3, S2.4) (FYC-59) et maquettes des trois schémas (FYC-60) | 29 et 30/11/2026 | https://github.com/maknaeq/fyc-cours/pull/51, https://github.com/maknaeq/fyc-cours/pull/52, https://github.com/maknaeq/fyc-cours/pull/58 |
| Grille comparative Laravel AI SDK et Spring AI, vierge et corrigée (FYC-42) | 30/11/2026 | https://github.com/maknaeq/fyc-cours/pull/54 |
| Séquence S2.1 : le contrat d'outil (FYC-99) | 30/11/2026 | Séquence clôturée dans Linear |
| Séquence S2.2 : workflow ou agent (FYC-104) | 02/12/2026 | Séquence clôturée dans Linear |
| Export docx : paragraphes justifiés | 30/11/2026 | https://github.com/maknaeq/fyc-cours/pull/57 |

### Erwin Gossin

| Tâche | Terminé le | Preuve |
|-------|------------|--------|
| Guide d'installation de l'environnement : Docker, Ollama, pgvector (FYC-29) | 30/11/2026 | https://github.com/maknaeq/fyc-cours/pull/43 |
| Support écrit S2.3 : récupérer l'information, plein texte puis vecteurs (FYC-54) | 30/11/2026 | https://github.com/maknaeq/fyc-cours/pull/56 |
| Matériel du TP S2.3 : jeu de 26 notes, squelette d'indexation pgvector, questions de référence et exercice de calcul du recall (FYC-55, FYC-56) | 01/12/2026 | https://github.com/maknaeq/fyc-cours/pull/61 |
| Script de la vidéo S2.3 : pgvector et mesure du recall (FYC-120, script seulement) | 02/12/2026 | https://github.com/maknaeq/fyc-cours/pull/65 |

## Avancement du cours

Deux chiffres, sur 15 h 00 de durée apprenant (`scripts/avancement.py`, export
Linear du 02/12/2026) :

- **Séquences terminées : 17 %** (2 h 30, 13 % au 30/11). Une séquence ne compte
  que lorsque toutes ses ressources (support, exercice, QCM, dépôt, vidéo) sont
  terminées. C'est le chiffre strict.
- **Prêt hors vidéos : 31 %** (4 h 35). Une séquence compte dès que tout ce qui
  n'est pas une vidéo est terminé. Il montre ce qui est écrit et codé quand les
  vidéos restent à tourner.

| Chapitre | Terminé | Prêt hors vidéos | Total |
|---|---:|---:|---:|
| 00 Présentation | 0 h 15 | 0 h 15 | 0 h 45 |
| 01 Architecture et IA | 0 h 00 | 1 h 20 | 2 h 15 |
| 02 Construire un agent | 2 h 15 | 3 h 00 | 3 h 00 |
| 03 à 05 | 0 h 00 | 0 h 00 | 9 h 00 |

Les chapitres 00 à 02 représentent 6 h 00 sur 15 h 00, soit 40 % de la durée
apprenant (voir la question 3). Sur ces trois chapitres, 4 h 35 sur 6 h 00 sont
prêts hors vidéos. Il manque, hors vidéos, deux éléments :

- le support de S1.3 (IA en ligne ou en local, 55 min de séquence) et la
  relecture de son QCM ;
- le script de vérification de l'environnement (00.3, 30 min de séquence).

Les cinq vidéos restantes des chapitres 00 à 02 (S1.1 ×2, S1.2, S1.3, S2.3) ont
leur script ; aucune n'est tournée. Le chapitre 02 est complet à une vidéo près.

## Tâches en cours au 02/12/2026

| Tâche | Responsable | Échéance | État |
|-------|-------------|----------|------|
| Vidéos S1.1 et S1.2 : tournage, montage, sous-titres (FYC-45, FYC-46, FYC-47) | Quentin Bauduin | 30/11/2026 | Scripts mergés, rien de tourné |
| Ajuster le ton des scripts vidéo (FYC-127) | Quentin Bauduin | 18/12/2026 | Règles dans la skill `script-video`, trois scripts réécrits, à valider sur la première prise |
| QCM et exercices du chapitre 01 (FYC-43) | Quentin Bauduin | 30/11/2026 | En relecture (lot C, Timothé) |
| Relecture croisée des chapitres 00 à 02 (FYC-62) | Quentin Bauduin, tous | 01/12/2026 | Répartition en lots mergée (PR #42), relectures à confirmer, voir `livrables/relecture-croisee.md` |
| Support S1.3 : IA en ligne ou en local (FYC-37) | Erwin Gossin | 30/11/2026 | En Todo |
| Vidéo S1.3 : un port, deux fournisseurs (FYC-48) | Kaan Topkaya | 30/11/2026 | Script mergé (PR #66), tournage à faire |
| Vidéo S2.3 : pgvector et mesure du recall (FYC-120) | Erwin Gossin | 30/11/2026 | Script mergé (PR #65), tournage à faire |
| Script de vérification de l'environnement (FYC-38) | Erwin Gossin | 30/11/2026 | Non livré, guide d'installation mergé |
| Dépôt Teams des chapitres 00 à 02 (FYC-63) | Erwin Gossin | 02/12/2026 | À faire |

## Blocages rencontrés

| Blocage | Impact | Résolution / décision |
|---------|--------|-----------------------|
| Des issues passaient Done au merge d'une PR dont la branche portait l'identifiant, sans que la séquence soit finie | Avancement affiché à 15 % au lieu de 6 % | Issues rouvertes, règle ajoutée : une PR qui ne termine pas l'issue ne porte pas l'identifiant dans son nom de branche |
| Ton des scripts vidéo trop haché, jugé « éclaté » à la lecture | Trois scripts à reprendre avant tournage | Règles tirées de transcripts de référence, ajoutées à la skill `script-video`, scripts réécrits en voix continue (PR #45, #59, #60). Validation définitive sur la première prise |
| Volume écrit au-dessus de la cible : environ 41 pages pour 30 attendues, chapitres 03 à 05 pas écrits | Il faudra couper dans le chapitre 02 en priorité | Question 1 au mentor ; vérification chiffrée prévue (FYC-88) |
| Support S1.3 (FYC-37) en Todo, vidéo S1.3 (FYC-48) au stade du script | S1.3 (55 min) ne compte pas dans l'avancement | À planifier avec Erwin et Kaan |
| Guide d'installation (00.3) mergé seulement le 30/11 | La page d'accueil en fait la condition d'entrée en séance 1 | Mergé (PR #43) ; reste le script de vérification (FYC-38, en Todo) |
| Plusieurs lectures possibles de « 50 % », des « 30 pages » et du « tiers écrit » | Risque de couper ou d'écrire à tort | Trois questions au mentor, ci-dessus |

## Retours de la séance 2 : état

| Retour du mentor | Action | Responsable | État |
|------------------|--------|-------------|------|
| La vidéo de présentation doit donner envie | FYC-31, FYC-30 | Quentin Bauduin | Terminée le 12/09/2026 |
| Le TP 1 n'a pas de consignes écrites | FYC-32 | Kaan Topkaya | Terminée |
| Renvoyer vers des ressources externes | FYC-33, FYC-34, FYC-35 | Quentin Bauduin, Kaan Topkaya | Terminées le 26 et 29/11/2026 |
| Piste bonus : vidéos de live coding | FYC-36 | Groupe | En réserve, non planifiée |

## Prochaines échéances

| Tâche | Responsable | Échéance |
|-------|-------------|----------|
| Relecture croisée des chapitres 00 à 02 (FYC-62), à finir | Tous | dès que possible |
| Document d'avancement et suivi Linear (FYC-64), à finir | Quentin Bauduin | dès que possible |
| Dépôt Teams des chapitres 00 à 02 (FYC-63) | Erwin Gossin | 02/12/2026 |
| Chapitres 03, 04 et 05, cas pratique, test final (FYC-83 à FYC-90) | Groupe | 30/12/2026 puis 06/01/2027 |
| Support de soutenance, version 0 (FYC-91) | Quentin Bauduin | 06/01/2027 |

# Séance 2 : 09/09/2026

**Attendu :** scénarisation finale, vidéo de présentation, bibliographie, 20 % des supports.

## Tâches terminées depuis la séance 1

| Tâche | Responsable | Terminé le | Preuve (lien, commit, capture) |
|-------|-------------|------------|--------------------------------|
| Mise en place de la gestion de projet et du suivi dans Linear (jalons, rôles, 21 tâches) | Quentin Bauduin | 08/09/2026 | https://linear.app/fyc/project/fyc-cours-ia-and-architecture-web-838bc16885f9 |
| Intégration des retours mentor S1 en actions suivies | Quentin Bauduin | 08/09/2026 | Tâches étiquetées « retour-mentor » dans Linear |
| Titre du cours et problématique rédigée (FYC-11) | Quentin Bauduin | 08/09/2026 | https://github.com/maknaeq/fyc-cours/pull/1 |
| Charte de mise en forme commune à tous les documents rendus | Quentin Bauduin | 08/09/2026 | Ce document |
| Activités synchrones remplacées par des activités autonomes (FYC-14) | Quentin Bauduin | 08/09/2026 | https://github.com/maknaeq/fyc-cours/pull/3 |
| Parcours unique Laravel, TP sans SDK (FYC-13) | Groupe, proposition de Kaan | 08/09/2026 | https://github.com/maknaeq/fyc-cours/pull/4 |
| Sous-issues du 20 % créées et réparties (FYC-26 à FYC-30) | Quentin Bauduin | 08/09/2026 | https://linear.app/fyc/project/fyc-cours-ia-and-architecture-web-838bc16885f9 |

## Tâches en cours au 09/09/2026

| Tâche | Responsable | Échéance | Avancement |
|-------|-------------|----------|------------|
| Scénarisation finale : périmètre, durée S3, ressources, vue d'ensemble (FYC-15, 16, 17, 12) | Quentin Bauduin | 09/09/2026 | Terminé, mergé |
| Support écrit S1.1 et S1.2, exercice et QCM corrigés (FYC-26) | Quentin Bauduin | 09/09/2026 | Terminé, mergé |
| Dépôt de départ du TP S1.4 (FYC-27) | Kaan Topkaya | 09/09/2026 | Terminé, dépôt public lié depuis le chapitre 01 |
| Cas fil rouge, app type Notion avec agents (FYC-28) | Timothé Geoffroy | 09/09/2026 | Terminé |
| Bibliographie aux normes (FYC-19) | Kaan Topkaya | 09/09/2026 | Terminé, chaque entrée vérifiée à la source |
| Publications scientifiques (FYC-20) | Timothé Geoffroy | 09/09/2026 | Terminé, 4 catégories ajoutées |
| Vidéo de présentation du cours, de l'équipe et des pré-requis (FYC-30) | Quentin Bauduin | 13/09/2026 | Tournée le 09/09, à refaire après le retour du mentor |
| Guide d'installation de l'environnement (FYC-29) | Erwin Gossin | 13/09/2026 | En cours |
| Charte graphique définitive, logos, page de garde (FYC-23) | Erwin Gossin | 02/12/2026 | Base mergée (PR #2), reste les logos |

## Blocages rencontrés

| Blocage | Impact | Résolution / décision |
|---------|--------|-----------------------|
| Deux parcours Spring et Laravel : trop large pour 15 h et activités de groupe impossibles sur Moodle | Scénarisation à revoir en profondeur | Parcours unique Laravel, TP sans SDK, Spring AI en comparaison lue (FYC-13, FYC-14) |
| Rôle « parcours Spring » sans objet après cette décision | Répartition à refaire | Timothé prend le fil rouge et les comparaisons (tableau des rôles ci-dessus) |
| Vidéo de présentation montrée en séance sans montage | Le mentor n'a vu que le rush et l'a jugé ennuyeux | Script réécrit avec accroche, nouvelle prise et montage avant le 13/09 (FYC-31, FYC-30) |

## Retours de la séance 2 et suite

Compte-rendu complet : `retours-mentor/2026-09-09-seance-2.md`. Quatre retours,
transformés en tâches Linear le 12/09/2026 (FYC-31 à FYC-36).

| Retour du mentor | Action | Responsable | Échéance |
|------------------|--------|-------------|----------|
| La vidéo de présentation doit donner envie, pas ouvrir sur « Bonjour » | Script réécrit : accroche, cible nommée, valeur montrée (FYC-31), puis nouvelle prise et montage (FYC-30) | Quentin Bauduin | 13/09/2026 |
| Le TP 1 n'a pas de consignes écrites | Fiche apprenant pas à pas : étapes numérotées, résultat attendu, critères de réussite, corrigé (FYC-32) | Kaan Topkaya | 13/09/2026 |
| Renvoyer vers des ressources externes là où une notion extérieure est manipulée | Rubrique « Ressources » normalisée dans le modèle de chapitre (FYC-33), chapitres 00 et 01 complétés (FYC-34), renvois en ligne dans les TP (FYC-35) | Quentin Bauduin, Kaan Topkaya | 02/12/2026 |
| Piste bonus : une vidéo de live coding par TP | Tâche ouverte en réserve, conditionnée à un cours complet et à la place restante dans l'enveloppe vidéo (FYC-36) | Groupe | non planifié |

## Rendu du week-end du 12 au 13/09/2026

| Livrable | Responsable | État |
|----------|-------------|------|
| Suivi Linear à jour : qui fait quoi, échéances, statuts réels | Quentin Bauduin | Fait. Export du jalon dans `livrables/suivi-linear.md` |
| Bibliographie aux normes (FYC-19, FYC-20) | Kaan Topkaya, Timothé Geoffroy | Fait |
| Vidéo de présentation montée et sous-titrée (FYC-30, FYC-31) | Quentin Bauduin | Fait le 12/09/2026 : script réécrit après le retour du mentor, nouvelle prise, montage et sous-titres. Remise directe sur Teams, pas d'hébergement public |

## Prochaines échéances

| Tâche | Responsable | Échéance |
|-------|-------------|----------|
| Rendu du week-end : suivi Linear, bibliographie, vidéo de présentation | Groupe | 13/09/2026 |
| Chapitres 00, 01 et 02 complets sur Teams (50 %) | Groupe | 02/12/2026 |
| Chapitres 03, 04 et 05, cas pratique, test final (100 %) | Groupe | 06/01/2027 |

# Séance 1 : 08/07/2026

Voir le document d'avancement remis à la séance 1. Backlog prévisionnel
(toutes les tâches « à faire »). Retour du mentor : ajouter échéances, statuts
réels, blocages et preuves d'avancement.
