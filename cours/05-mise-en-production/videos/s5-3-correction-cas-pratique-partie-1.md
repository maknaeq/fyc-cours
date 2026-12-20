# Vidéo : Correction du cas pratique, partie 1

- Durée cible : 7 min (budget dans `livrables/budget-video.md`, limite FYC : 8 min par vidéo). Le script fait 5 min 01 au débit de référence de 145 mots par minute (5 min 12 à 140), pauses comprises. À chronométrer au débit réel de l'intervenant.
- Intervenant : Quentin Bauduin, voix sur écran, pas de face caméra. Ton de quelqu'un qui corrige en direct et dit ce qu'il voit (voir la compétence `script-video`, section « Parler comme on montre »).
- Format : screencast de la fiche de référence (document Word ou PDF) et de la grille, police 18 pt au moins, une seule fenêtre à la fois. Actions et incrustations entre crochets, elles ne se lisent pas.
- Mots : 714 (140 mots par minute)
- Place dans le parcours : séquence S5.3, juste après le cas pratique. L'apprenant a rédigé et déposé sa fiche d'architecture de NoteFlow. Il connaît la grille. Il a la fiche de référence sous les yeux (corrigé). Il regarde la partie 1 (rubriques 1 à 3), puis la partie 2 (rubriques 4 à 6), puis passe le test final.
- Ce que le spectateur doit retenir : une fiche d'architecture se juge à ce qu'elle justifie, pas à ce qu'elle décrit : pour chaque rubrique, un choix, une alternative réaliste et une raison appuyée sur un fait.
- Sources : `cours/05-mise-en-production/cas-pratique.md` (fiche de référence commentée, grille, erreurs fréquentes) ; corrigé de l'exercice 3 du chapitre 02 (`exercices.md`) pour les mesures de recall ; entrée Mistral de `livrables/bibliographie.md` pour les prix.

## À faire au tournage

- Ouvrir la fiche de référence telle que l'apprenant la reçoit (`05-exercices-corrige.docx`, section du cas pratique), avec la grille à côté.
- Préparer les deux encadrés « Version A » et « Version B » de la rubrique 1 (texte repris du script) et le tableau de recall@5 de l'exercice 3 du chapitre 02.
- Les chiffres dits viennent du corrigé de l'exercice 3 du chapitre 02 (recall@5, question 5, similarité de la question hors corpus). Si le corrigé change, corriger le script.
- Si la prise dépasse la cible, couper en premier l'erreur « alternative de façade ».
- Non tourné ni chronométré à voix haute : à faire à la première prise.

## Script

[Écran : la fiche de référence du cas pratique, rubrique 1 ouverte à côté de la grille d'évaluation]

Si vous n'avez pas encore rédigé votre fiche, mettez la vidéo en pause. Vous reviendrez quand elle sera faite, parce qu'une correction ne sert que si on a déjà buté sur les mêmes choix. Vous êtes là ? Alors on commence par ce qui distingue une bonne fiche d'une fiche moyenne : justifier, plutôt que décrire.

[Écran : deux encadrés côte à côte, « Version A » et « Version B » de la rubrique 1, le texte s'affiche]

Voici deux versions de la première rubrique. Dans la version A, on lit : « Nous avons utilisé un port, trois adaptateurs, et nous avons écrit l'adaptateur nous-mêmes. » Dans la version B : « Le cœur métier ne connaît qu'un port. Nous avons écarté le Laravel AI SDK comme dépendance directe, parce que ses types se répandraient dans les cas d'usage. » Mettez deux secondes en pause : laquelle donne au responsable technique de quoi décider ?

[Pause de 6 secondes]

[Écran : la version A passe en gris, la version B est surlignée]

La B, évidemment. Pourtant les deux disent la même chose sur le code. La A décrit : elle dit ce qui existe. La B justifie : elle dit ce qu'on a refusé, et pourquoi. Avec la A, le responsable ne peut rien faire, puisqu'il ne sait pas si le choix est bon. Avec la B, il peut dire non, parce qu'il voit l'argument. C'est exactement ce que la grille note : un choix, une alternative réaliste, une raison appuyée sur un fait.

[Écran : la grille d'évaluation, les colonnes 0 à 3 points]

Un mot sur la grille, avant de continuer. Chaque rubrique vaut trois points, selon trois critères : le choix, l'alternative, la raison. Pour chaque rubrique, vous prenez la plus basse des trois notes. Donc une raison absente fait tomber la rubrique, même si le choix est très bien écrit. Et c'est voulu : une fiche qui décrit sans justifier obtient très peu de points. Gardez ça en tête pour vous noter.

[Écran : la rubrique 1 de la fiche de référence en entier, les trois lignes « Choix », « Alternative écartée », « Raison » surlignées une à une]

Reprenons la rubrique 1 en entier. Le choix : un port, LlmPort, trois adaptateurs, et un adaptateur écrit à la main. L'alternative : le Laravel AI SDK dans le cœur métier. La raison : avec un port, changer de fournisseur ou tester sans réseau se règle à un seul endroit. Avec le SDK au milieu, tout passerait par lui. Regardez aussi la dernière phrase. Rien n'interdit d'écrire un jour un quatrième adaptateur qui s'appuie sur le SDK. La fiche dit donc ce que le choix coûte, du code en plus, et comment on le renverserait. C'est ce qui la rend crédible.

[Écran : le même passage, avec en marge « Alternative de façade : une solution que personne n'aurait choisie »]

Une erreur revient souvent ici : l'alternative de façade. On écrit « nous avons écarté une solution sans IA », alors que personne n'y pensait. Écrivez plutôt celle que votre voisin aurait choisie, celle qui tentait vraiment.

[Écran : la rubrique 2, puis un rappel de l'exercice 2 du chapitre 02 (les comptes-rendus du soir)]

Rubrique 2, pourquoi un agent. La faute classique, c'est de défendre l'agent par principe. Ici, la fiche le limite. Pour l'assistant, où l'utilisateur pose une question libre, on ne sait pas d'avance quels outils vont s'enchaîner : un agent se justifie. Pour le traitement du soir des comptes-rendus, c'est différent. Deux étapes sur trois sont des règles fixes, un doublon, une date valide, que le code applique mieux que le modèle. Là, un workflow suffit. Et l'agent reste borné. Il a un plafond d'étapes et un budget de tokens. Il ne crée aucune tâche sans une confirmation qui montre l'action exacte.

[Écran : la rubrique 3, le tableau de recall@5 de l'exercice 3 du chapitre 02 en incrustation]

Rubrique 3, la récupération. La fiche s'appuie sur la mesure de la séance 2. Cinq questions de référence, un recall@5 de zéro virgule sept en plein texte, et de zéro virgule huit en vectoriel. Ça ne prouve pas que le vectoriel est meilleur, et la fiche le dit. L'écart est d'une demi-note, sur une seule question. Ce qu'elle retient à la place, c'est que les deux ne se trompent pas aux mêmes endroits. Sur la question cinq, le plein texte trouve la note six, et le vectoriel obtient zéro. Sur une question hors corpus, le vectoriel renvoie quand même cinq notes, avec une meilleure similarité de zéro virgule dix. Il faut donc un seuil, autour de zéro virgule deux, calibré sur vos propres questions. Alors on garde les deux recherches, et on le dit avec sa limite : cinq questions.

[Écran : retour sur la grille, les trois premières lignes surlignées]

Voilà pour les trois premières rubriques. Dans la partie 2, on fait les trois dernières : le coût, la sécurité et la mise en production. Si vos trois premières rubriques donnent chacune un choix, une alternative et une raison, vous avez déjà l'essentiel. Sinon, reprenez-les maintenant, puis revenez.

## Plan de montage

À recaler sur la première prise. Temps calculés à 140 mots par minute, pauses comprises.

| Début | Plan | Fin |
|---|---|---|
| 0:00 | la fiche de référence du cas pratique, rubrique 1 ouverte à côté de la grille d'évaluation | 0:24 |
| 0:24 | deux encadrés côte à côte, « Version A » et « Version B » de la rubrique 1, le texte s'affiche | 1:03 |
| 1:03 | la version A passe en gris, la version B est surlignée | 1:38 |
| 1:38 | la grille d'évaluation, les colonnes 0 à 3 points | 2:09 |
| 2:09 | la rubrique 1 de la fiche de référence en entier, les trois lignes « Choix », « Alternative écartée », « Raison » surlignées une à une | 2:52 |
| 2:52 | le même passage, avec en marge « Alternative de façade : une solution que personne n'aurait choisie » | 3:08 |
| 3:08 | la rubrique 2, puis un rappel de l'exercice 2 du chapitre 02 (les comptes-rendus du soir) | 3:51 |
| 3:51 | la rubrique 3, le tableau de recall@5 de l'exercice 3 du chapitre 02 en incrustation | 4:51 |
| 4:51 | retour sur la grille, les trois premières lignes surlignées | 5:12 |

Sous-titres : vérifier « NoteFlow », « LlmPort », « recall@5 », « Mistral », « idempotence » dans la transcription automatique.
