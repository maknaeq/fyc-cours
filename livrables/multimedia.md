---
title: "Part de multimédia par chapitre"
subtitle: "Projet FYC 2026-2027"
---

<!--
Retour du mentor, séance 3 (02/12/2026) : le « minimum 1/3 écrit, 1/3 vidéo » se
mesure par chapitre et le tiers « vidéo » désigne le multimédia (vidéo, image,
graphique, schéma, tout ce qui n'est pas du texte). Tâche FYC-128.
Les chiffres viennent de `scripts/multimedia.py` : à relancer avant chaque
séance, puis recopier le tableau ci-dessous.
-->

# Ce qui est mesuré

Mesure au 18/12/2026, sur le dépôt et sur `livrables/budget-video.md`.

- **Vidéo (min)** : durées cibles du budget vidéo. Aucune durée réelle n'est
  encore relevée, sauf les deux vidéos déjà tournées (présentation, boucle
  d'agent S2.2) qui n'y sont pas saisies.
- **Images et schémas** : `![légende](assets/…)` insérés dans les fichiers du
  chapitre.
- **Texte et code** : signes du chapitre (même périmètre que `scripts/stats.sh`),
  blocs de code séparés du texte.
- **Vidéo / durée** : minutes de vidéo divisées par la durée apprenant du
  chapitre. C'est le seul rapport qui compare du multimédia à une durée, parce
  qu'une image ou un schéma n'a pas de durée de visionnage définie. Je n'en
  invente pas.
- **Visuels / page** : images et schémas par page de 4 000 signes de texte.

Ne sont pas comptés : le code des TP, les tableaux, les captures de résultats
(il n'y en a pas encore : section « Résultat attendu », FYC-130 et FYC-131).
Le code et les tableaux sont-ils du multimédia ? Le retour du mentor ne le dit
pas.

# Résultat

| Chapitre | Durée (min) | Vidéos (nb) | Vidéo (min) | Images et schémas | Texte (signes) | Code (signes) | Vidéo / durée | Visuels / page |
|---|---|---|---|---|---|---|---|---|
| 00 | 45 | 1 | 3 | 0 | 25002 | 1439 | 7 % | 0.00 |
| 01 | 135 | 4 | 19 | 0 | 41722 | 4211 | 14 % | 0.00 |
| 02 | 180 | 2 | 12 | 3 | 82657 | 7351 | 7 % | 0.15 |
| 03 | 180 | 3 | 18 | 0 | 310 | 0 | 10 % | n/a |
| 04 | 180 | 2 | 12 | 0 | 309 | 0 | 7 % | n/a |
| 05 | 180 | 3 | 22 | 0 | 297 | 0 | 12 % | n/a |
| Total | 900 | | 86 | | | | 10 % | |

Avec la vidéo de résumé du chapitre 00 (FYC-129, 4 minutes au plus), le
chapitre 00 passe à 7 minutes de vidéo, soit 16 % de ses 45 minutes.

# Lecture

- **Aucun chapitre n'atteint un tiers** si on mesure en durée avec les seules
  vidéos. Le meilleur est le chapitre 01 (14 %), le total est de 10 %.
- **Atteindre un tiers en durée est impossible avec l'enveloppe actuelle.** Un
  tiers de 900 minutes fait 300 minutes. Les vidéos en font 86 (consigne FYC :
  environ 1 h 30). Il manquerait environ 214 minutes de multimédia, que les
  images et les schémas ne combleront pas.
- **Les schémas sont rares.** Le dépôt contient trois images, toutes au
  chapitre 02. Les chapitres 00 et 01 n'en ont aucun (le chapitre 01 est le
  plus visuel dans sa matière : couches, port et adaptateurs, appel d'IA dans
  un contrôleur). La scénarisation ne prévoit un schéma que pour S2.1, S2.2 et
  S2.3.
- **Les chapitres 03 à 05 ne sont pas écrits** : seules leurs vidéos prévues
  se comptent.

# Ce qu'il faut décider

Le retour du mentor dit « par chapitre » mais pas « tiers de quoi ». Trois
lectures sont possibles ; la deuxième se mesure déjà avec ce tableau.

1. **En durée apprenant.** Impossible à tenir (voir ci-dessus), sauf à compter
   comme multimédia des activités (TP, exercices) qui n'en sont pas.
2. **En volume de contenu** : un tiers des supports d'un chapitre n'est pas du
   texte. Il reste à définir l'unité (un schéma vaut combien de pages ?).
   Le tableau donne les éléments, pas un seuil.
3. **En nombre de ressources** par chapitre (une vidéo, un schéma, une capture
   comptent chacun comme une ressource face aux sections de texte).

Proposition : poser la question en une phrase à la séance 4 (« tiers de quoi,
durée ou nombre de ressources ? ») en montrant ce tableau, et en attendant
ajouter ce qui coûte peu et sert l'apprenant dans tous les cas.

# Tâches proposées

Non créées dans Linear : elles attendent l'accord de Quentin.

| Chapitre | Quoi | Qui |
|---|---|---|
| 01 | Schémas de S1.1 (couches, port et adaptateurs) et de S1.2 (appel d'IA dans un contrôleur, trois délais) | À répartir. Le chapitre 01 est à Quentin et à Kaan (S1.3) |
| 00 | Vidéo de résumé (FYC-129) et un schéma du parcours des cinq séances | Quentin |
| 02 | Captures des résultats attendus du TP S2.3 (FYC-131) et S2.4 (FYC-130) | Erwin, Kaan |
| 03, 04, 05 | Un schéma par séquence de support, prévu dans les issues « exercices, QCM et schémas » (FYC-71, FYC-79, FYC-84) | Kaan, Timothé, Erwin |

Les schémas sont construits par l'équipe (règle du `CLAUDE.md`) : l'agent
propose la structure en Mermaid, un membre la redessine.
