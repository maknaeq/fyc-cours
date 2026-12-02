---
title: "Point d'avancement, séance 3"
subtitle: "Projet FYC 2026-2027 : cours « Concevoir une application web maintenable intégrant un agent IA »"
author: "Quentin Bauduin, Timothé Geoffroy, Kaan Topkaya, Erwin Gossin"
date: "2 décembre 2026"
---

<!--
Version courte pour le mentor : pas de lien vers le dépôt (il n'y a pas accès),
pas de numéro d'issue. Le détail avec les preuves est dans
livrables/avancement.md (suivi interne). À régénérer le 01/12 avec les chiffres
du jour. Mis à jour le 02/12 (première version du 30/11).
-->

# L'essentiel

**Attendu à la séance 3 :** chapitres 00, 01 et 02 sur Teams (50 % du cours).

**Où nous en sommes :**

- **Texte :** les chapitres 00, 01 et 02 sont écrits, avec leurs exercices et
  leurs QCM. Il manque le support de la séquence S1.3 (IA en ligne ou en local).
- **Code :** les dépôts de TP des chapitres 01 et 02 sont livrés (étude de cas,
  TP « un port, trois adaptateurs », TP « agent NoteFlow » avec son corrigé).
- **Vidéos :** c'est notre retard. Deux vidéos sont tournées, montées et
  sous-titrées : la présentation du cours et la boucle d'agent (S2.2). Les
  scripts des trois vidéos du chapitre 01 (S1.1, S1.2), de la vidéo S1.3 et de la vidéo S2.3 sont écrits,
  aucune de ces cinq vidéos n'est encore tournée.
- **Chiffres :** 31 % du cours est prêt hors vidéos (4 h 35 sur 15 h : texte,
  exercices, QCM et code terminés). 17 % est terminé au sens strict (2 h 30,
  13 % le 30/11), parce qu'une séquence ne compte alors que quand toutes ses
  parties, vidéo comprise, sont finies. Les chapitres 00 à 02 représentent 40 %
  de la durée apprenant (6 h sur 15 h), pas 50 %. Sur ces trois chapitres, 4 h 35
  sur 6 h sont prêtes hors vidéos.

# Avancement par chapitre

| Chapitre | Durée | Texte | Exercices et QCM | Code | Vidéos | Prêt hors vidéos | Terminé avec vidéos |
|----------|------:|-------|------------------|------|--------|-----------------:|--------------------:|
| 00 Présentation | 45 min | Écrit | Test de positionnement (14 questions) | Guide d'installation (Docker, Ollama, pgvector) | Présentation tournée et montée | 15 min sur 45 | 15 min sur 45 |
| 01 Architecture et IA | 2 h 15 | S1.1 et S1.2 écrits, S1.3 à écrire | Exercice, QCM de 7 questions, grille comparative | Étude de cas, TP S1.3, dépôts d'exemple Laravel et Spring | 4 scripts écrits (S1.1, S1.2, S1.3), aucune vidéo tournée | 80 min sur 135 | 0 min sur 135 |
| 02 Construire un agent | 3 h | S2.1, S2.2 et S2.3 écrits | Trois exercices, QCM | TP NoteFlow et corrigé, matériel du TP S2.3 livré | Vidéo S2.2 montée, script S2.3 écrit, 3 schémas à redessiner | 3 h sur 3 h | 2 h 15 sur 3 h |
| 03 à 05 | 9 h | À écrire | À écrire | À écrire | À faire | 0 | 0 |

Les 15 min du chapitre 00 sont les séquences 00.1 et 00.2. Les 30 min de 00.3 (installation) attendent le script de vérification de l'environnement. Au chapitre 01, les 55 min de S1.3 attendent le support « IA en ligne ou en local ».

Volume écrit : environ 41 pages pour une cible de 30 (voir la question 1).

# Qui a fait quoi

| Membre | Livrables depuis la séance 2 |
|--------|------------------------------|
| Quentin Bauduin | Cadrage du cours en 15 h, chapitres 00 et 01 repris et complétés, test de positionnement, page d'accueil, budget vidéo, scripts des trois vidéos du chapitre 01, répartition de la relecture croisée, suivi du projet |
| Kaan Topkaya | Dépôts de TP des chapitres 01 et 02 et corrigé du TP S2.4, script de la vidéo S1.3, renvois vers la documentation dans les TP, charte graphique et mise en page de l'export |
| Timothé Geoffroy | Dépôts d'exemple Laravel et Spring, supports S2.1 et S2.2, étude de cas et exercices, QCM du chapitre 02, grille comparative, vidéo S2.2 (tournée et montée), maquettes des schémas |
| Erwin Gossin | Guide d'installation, support S2.3 (récupérer l'information), matériel du TP S2.3, script de la vidéo S2.3 |

# Blocages et décisions

| Sujet | Effet | Décision |
|-------|-------|----------|
| Les vidéos arrivent après les textes | Aucune séquence du chapitre 01 n'est terminée, alors que le chapitre 02 avance | Tournage des trois vidéos du chapitre 01 en priorité, durées réelles suivies dans un budget vidéo (15 vidéos, 86 min prévues sur 90) |
| Volume écrit au-dessus de la cible | 41 pages au lieu de 30, et trois chapitres restent à écrire | Couper d'abord dans le chapitre 02 après réponse à la question 1 |
| Ton des scripts vidéo trop haché | Scripts repris avant tournage | Règles de ton écrites à partir de cours en ligne de référence, scripts réécrits en voix continue, validation sur la première prise |
| Support S1.3 pas commencé, vidéo S1.3 au stade du script | S1.3 (55 min) ne compte pas dans l'avancement | À planifier |

# Questions pour vous

1. **Les 30 pages :** le document de présentation du projet demande « l'équivalent
   de 30 pages écrites, 20 % autorisé sur illustrations, codes ». Est-ce un
   plafond ou un ordre de grandeur, et le code des TP compte-t-il dans les
   30 pages ou dans les 20 % ?
2. **Le tiers écrit et le tiers vidéo :** « minimum 1/3 écrit, 1/3 vidéo » se
   mesure-t-il en durée, en nombre de supports ou en volume produit ? Le même
   document demande environ 1 h 30 de vidéo sur 10 à 15 h de cours (10 % de la
   durée), ce qui ne tient pas si le tiers se compte en durée.
3. **Le 50 % de la séance 3 :** chapitres 00 à 02 complets, c'est 40 % de la
   durée apprenant. Le 50 % se compte-t-il en durée, en chapitres ou en
   séquences ?

# Prochaines échéances

| Échéance | Livrable | Responsable |
|----------|----------|-------------|
| à finir | Relecture croisée des chapitres 00 à 02 (chaque texte relu par un autre membre) | Tous |
| 02/12/2026 | Dépôt des chapitres 00 à 02 sur Teams | Erwin Gossin |
| 18/12/2026 | Ajustements des scripts vidéo après tournage | Quentin Bauduin |
| 30/12/2026 | Chapitres 03 à 05, cas pratique et ses corrections, test final (40 QCM) | Groupe |
| 06/01/2027 | 100 % du cours sur Teams | Groupe |
| 03/02/2027 | Soutenance | Groupe |

Suivi des tâches : [projet Linear](https://linear.app/fyc/project/fyc-cours-ia-and-architecture-web-838bc16885f9).
