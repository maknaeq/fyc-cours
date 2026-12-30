# Relecture croisée des chapitres 00 à 02

Livrable de l'issue FYC-62 (annexe), échéance 1er décembre 2026, avant le dépôt du
50 % sur Teams (séance 3, 2 décembre). Ce fichier répartit la relecture, donne la
liste de contrôle et garde la trace de ce qui a été relu.

## Pourquoi maintenant

La règle 2 de `charte/regles-redaction.md` demande qu'un membre relise et valide
tout texte rédigé avec l'IA avant son merge sur `main` : l'auteur de la PR l'a
fait (case « Relu par un humain » cochée dans les PR mergées).
La relecture croisée est une **seconde lecture**, par quelqu'un qui n'a pas
écrit ni fait écrire le texte : elle attrape ce que l'auteur ne voit plus
(promesses non tenues, passages obscurs pour qui n'a pas suivi la conversation,
erreurs recopiées de la source). Elle précède le dépôt sur Teams.

## Périmètre et répartition

Personne ne relit ce qu'il a écrit ou fait écrire. Les tailles sont les
caractères des fichiers, README compris, à titre d'ordre de grandeur
(`scripts/stats.sh` en compte moins) ; une page fait 4 000 signes.

| Lot | Contenu | Taille (pages) | Auteur | Relecteur |
|---|---|---|---|---|
| A | Chapitre 00 : accueil, test de positionnement, consigne, README | 20 710 (5,2) | Quentin | Kaan |
| B | Chapitre 00 : script de la vidéo de présentation (tournée) | 5 430 (1,4) | Quentin | Kaan |
| C | Chapitre 01 : support, exercices, QCM, README | 52 907 (13,2) | Quentin, Kaan | Timothé |
| D | Chapitre 01 : trois scripts vidéo | 17 065 (4,3) | Quentin | Kaan |
| E | Chapitre 01 : TP S1.3, étude de cas S1.2 (dépôt `fyc-tp`, livré en zip) | dépôts | Kaan | Erwin |
| F | Chapitre 01 : dépôts d'exemple Laravel et Spring (`notion-lite-*`, livrés en zip) | dépôts | Timothé | Erwin |
| G1 | Chapitre 02 : S2.1 (support, encart SDK et Spring AI, exercice 1) et fil rouge | 23 672 (5,9) | Timothé, Kaan | Quentin |
| G2 | Chapitre 02 : S2.2 (support, étude de cas et exercice 2, script de la vidéo, maquettes des schémas) | 33 041 (8,3) | Timothé | Erwin |
| G3 | Chapitre 02 : S2.3 (support écrit, récupérer l'information) | 18 449 (4,6) | Erwin | Timothé |
| G4 | Chapitre 02 : QCM (dix questions S2.1, S2.2, S2.4 ; PR #58 pour S2.3) | 8 897 (2,2) | Timothé | Quentin |
| H | Chapitre 00 : guide d'installation (00.3) | 9 935 (2,5) | Erwin | Timothé |

Le fichier `exercices.md` du chapitre 02 (13 807 signes, deux exercices) n'est
pas compté à part : l'exercice 1 va avec G1, l'exercice 2 avec G2.

Pourquoi ces choix : Erwin relit les dépôts parce qu'il peut les lancer (Docker,
Ollama) : c'est la seule façon de confirmer les valeurs que la vidéo du timeout
réel affiche (erreur 500 à 30 s, `cURL error 28`, erreur 504 à 20 s, deux
processus actifs à 24 s). Timothé prend le plus gros lot du chapitre 01 parce
qu'il n'a écrit aucune ligne de son support. Chaque lot du chapitre 02 est relu
par quelqu'un qui n'en est pas l'auteur : le chapitre est écrit par Timothé,
Kaan et Erwin, donc Quentin relit S2.1 et le QCM, Erwin relit S2.2, Timothé
relit S2.3 (écrit par Erwin) et le guide d'installation. Le lot G ne couvre pas
encore S2.4 (TP de Kaan) ni les schémas redessinés : ils s'ajoutent quand ils
sont mergés.

Les lots changent avec ce qui est mergé avant le 1er décembre : tout nouveau
support du 50 % s'ajoute à cette table avec son relecteur.

## Liste de contrôle

À copier dans la review de la PR ou dans le commentaire Linear de FYC-62.

**Pour tout texte**

- [ ] `scripts/lint.sh` et `scripts/build.sh <chapitre>` passent.
- [ ] Chaque affirmation technique vérifiable a une source dans
      `livrables/bibliographie.md` ou un lien en ligne qui s'ouvre. Les versions
      ont été revérifiées (Laravel, PHP, Ollama).
- [ ] Une affirmation absolue sur un comportement qui dépend du fournisseur
      (facturation, quotas, délais) est nuancée.
- [ ] Le texte tient ce qu'il promet : un renvoi vers une section, un dépôt, une
      vidéo ou un corrigé qui existe.
- [ ] Les durées et les objectifs sont ceux de `livrables/scenarisation.md`.
- [ ] Le texte se lit seul : un apprenant qui connaît PHP et Laravel, mais pas
      l'IA, le comprend sans avoir suivi la conversation d'équipe.

**Support écrit**

- [ ] Chaque section a son mini-exercice et sa réponse juste après.
- [ ] Le code PHP est celui du dépôt du TP (même noms de classes et de méthodes).
- [ ] Une section qui répète ce qu'une autre dit est coupée ou renvoie à l'autre.

**QCM et exercices**

- [ ] Une seule bonne réponse, sans indice de longueur ou de formulation.
- [ ] Chaque option a son explication.
- [ ] Le corrigé de l'exercice dit comment vérifier sa propre réponse.

**TP et dépôts**

- [ ] Le dépôt se dézippe et se lance en suivant le seul énoncé.
- [ ] Les tests annoncés passent (nombre et nom).
- [ ] Un résultat d'essai cité dans un énoncé ou une vidéo a été observé, pas
      déduit.

**Script vidéo**

- [ ] La durée estimée vient de `scripts/duree_video.py` et ne dépasse pas 8 min.
- [ ] La ligne « Place dans le parcours » est exacte.
- [ ] Le ton est celui d'une personne qui parle à une autre : lu à voix haute, on
      ne bute sur aucune phrase.

## Points ouverts à trancher à la relecture

Ils sont aussi listés dans les corps de PR (« À relire en priorité »).

- **Budget de signes du chapitre 01** : `cours.md` pèse 32 100 signes contre 24 800
  avant la refonte pédagogique ; le chapitre fait 11,4 pages sur les ~30 du cours,
  avec quatre chapitres à écrire. Garder, ou couper (encarts CQRS et Spring,
  explications de QCM).
- **Durée de lecture de S1.1** : prévue 24 min, probablement 30 avec les quatre
  mini-exercices. À chronométrer.
- **Promesses de la page d'accueil** (`accueil.md`) : un dépôt de départ et un
  corrigé pour chaque TP, un mini-exercice par section, le fil rouge dès la
  séance 2. Elles ne sont tenues aujourd'hui que pour le chapitre 01.
- **Nom du fil rouge** : « Notion Lite » dans les dépôts d'exemple, « NoteFlow »
  dans la page d'accueil et la suite des TP. Un seul nom à choisir.
- **Test de positionnement** : distracteurs faibles aux questions 4, 9 et 10 ;
  explications par option absentes aux questions 1 à 10.
- **Volume du cours** : `scripts/stats.sh` donne 38,8 pages au 30/11 (chapitre 00
  : 6,5 ; chapitre 01 : 11,5 ; chapitre 02 : 20,6, S2.4 pas encore écrite) pour
  une cible d'environ 30 pages, avec les chapitres 03 à 05 encore vides. Il
  faut décider où couper (chapitre 02 en premier : 20,6 pages pour 180 minutes,
  contre 11,5 pour 135 au chapitre 01), avant d'écrire la suite. C'est aussi
  l'objet de FYC-88 (vérification des contraintes chiffrées).
- **Ce que veut dire « 50 % »** : les chapitres 00 à 02 représentent 360 minutes
  sur 900, soit 40 % du cours à la durée apprenant. Le plan et l'avancement
  parlent de « chapitres 00, 01 et 02 complets (50 %) » : un des deux chiffres
  est à corriger, ou une partie du chapitre 03 doit être prête à la séance 3.
- **Ton des scripts vidéo** : jugé trop peu parlé (FYC-127). À régler après le
  premier tournage.

## Suivi

À remplir par chaque relecteur. « Corrections » renvoie à la PR qui les applique.

| Lot | Relecteur | Date | Verdict | Corrections |
|---|---|---|---|---|
| A | Kaan | 30/11 | | Retouches déjà sur `main` : 63c6ab3, 418e341, f82656d (reprise de remarques de Timothé sur l'accueil). Le verdict reste à écrire par Kaan |
| B | Kaan | | | |
| C | Timothé | | | |
| D | Kaan | | | |
| E | Erwin | | | |
| F | Erwin | | | |
| G1 | Quentin | | | |
| G2 | Erwin | | | |
| G3 | Timothé | | | |
| G4 | Quentin | | | |
| H | Timothé | | | |
