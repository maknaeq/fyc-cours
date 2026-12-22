# Vidéo : Correction du cas pratique, partie 1

- Durée cible : 7 min (limite FYC : 8 min). Estimation pour ce texte : entre 4 min 53 et 6 min 11 (140 à 110 mots par minute, pauses comprises), à relever sur la vidéo montée.
- Intervenant : Quentin Bauduin, voix sur écran, pas de face caméra. Texte écrit à sa voix (compétence `script-video`, « Parler comme on montre »).
- Format : screencast de la fiche de référence (document Word ou PDF) et de la grille, police 18 pt au moins, une seule fenêtre à la fois. Actions et incrustations entre crochets, elles ne se lisent pas.
- Mots : 670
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

Aujourd'hui, on corrige le cas pratique, avec les trois premières rubriques. Si votre fiche n'est pas écrite, mettez en pause et revenez après : une correction sert surtout quand on a déjà hésité sur les mêmes choix. Et le point sur lequel je vais insister, c'est la différence entre décrire et justifier.

[Écran : deux encadrés côte à côte, « Version A » et « Version B » de la rubrique 1, le texte s'affiche]

Là, j'ai mis deux versions de la première rubrique. La version A dit : « Nous avons utilisé un port, trois adaptateurs, et nous avons écrit l'adaptateur nous-mêmes. » La version B dit : « Le cœur métier ne connaît qu'un port. Nous avons écarté le Laravel AI SDK comme dépendance directe, parce que ses types se répandraient dans les cas d'usage. » Mettez en pause : avec laquelle votre responsable technique peut prendre une décision ?

[Pause de 6 secondes]

[Écran : la version A passe en gris, la version B est surlignée]

C'est la B. Les deux parlent pourtant du même code. La A décrit, elle dit ce qui existe. La B justifie, elle dit ce qu'on a refusé et pourquoi. Avec la A, le responsable ne sait pas si le choix est bon. Avec la B, il peut vous dire non, parce qu'il voit l'argument. Et c'est ce que la grille note : un choix, une alternative réaliste, et une raison appuyée sur un fait.

[Écran : la grille d'évaluation, les colonnes 0 à 3 points]

Je passe sur la grille. Chaque rubrique vaut trois points, avec ces trois critères, et on garde la plus basse des trois notes. Donc s'il manque la raison, la rubrique tombe, même si le choix est très bien écrit. Une fiche qui décrit sans justifier a très peu de points, et c'est voulu.

[Écran : la rubrique 1 de la fiche de référence en entier, les trois lignes « Choix », « Alternative écartée », « Raison » surlignées une à une]

Ensuite, la rubrique 1 en entier. Le choix : un port, LlmPort, trois adaptateurs, et un adaptateur écrit à la main. L'alternative : le Laravel AI SDK dans le cœur métier. La raison : avec un port, changer de fournisseur ou tester sans réseau se règle à un seul endroit. La dernière phrase compte aussi : rien n'interdit d'écrire plus tard un quatrième adaptateur qui s'appuie sur le SDK. Donc la fiche dit ce que le choix coûte, du code en plus, et comment revenir dessus. Pour moi, c'est ce qui la rend crédible.

[Écran : le même passage, avec en marge « Alternative de façade : une solution que personne n'aurait choisie »]

L'erreur que je surveillerais ici, c'est l'alternative de façade. On écrit « nous avons écarté une solution sans IA », alors que personne n'y pensait. Écrivez plutôt celle qui vous tentait vraiment.

[Écran : la rubrique 2, puis un rappel de l'exercice 2 du chapitre 02 (les comptes-rendus du soir)]

Rubrique 2 : pourquoi un agent ? Le piège, c'est de le défendre par principe. La fiche pose une limite. Pour l'assistant, l'utilisateur pose une question libre, et on ne sait pas d'avance quels outils vont s'enchaîner, donc un agent se justifie. Pour le traitement du soir des comptes-rendus, deux étapes sur trois sont des règles fixes, un doublon, une date valide, et le code les applique mieux qu'un modèle. Là, un workflow suffit, c'est-à-dire des étapes fixées à l'avance dans le code. Et l'agent reste borné : un plafond d'étapes, un budget de tokens, et aucune tâche créée sans que l'utilisateur confirme l'action exacte.

[Écran : la rubrique 3, le tableau de recall@5 de l'exercice 3 du chapitre 02 en incrustation]

Rubrique 3 : la récupération. La fiche reprend la mesure de la séance 2. Sur cinq questions de référence, on a un recall@5 de zéro virgule sept en plein texte, et de zéro virgule huit en vectoriel. La fiche dit que ça ne prouve pas que le vectoriel est meilleur, parce que l'écart est d'une demi-note sur une seule question. Ce qui m'intéresse, c'est que les deux ne se trompent pas au même endroit. Sur la question cinq, le plein texte trouve la note six, et le vectoriel obtient zéro. Et sur une question hors corpus, le vectoriel renvoie quand même cinq notes, avec une meilleure similarité de zéro virgule dix. Donc il faut un seuil, autour de zéro virgule deux, réglé sur vos propres questions. On garde les deux recherches, et on écrit la limite : cinq questions.

[Écran : retour sur la grille, les trois premières lignes surlignées]

Donc on a vu les trois premières rubriques. Si chacune des vôtres a un choix, une alternative et une raison, vous avez l'essentiel. Sinon, reprenez-les maintenant. Dans la partie 2, on fait la résilience et le coût, la sécurité, et la mise en production.

## Plan de montage

À recaler sur la première prise. Temps calculés à 110 mots par minute, pauses comprises.

| Début | Plan | Fin |
|---|---|---|
| 0:00 | la fiche de référence du cas pratique, rubrique 1 ouverte à côté de la grille d'évaluation | 0:28 |
| 0:28 | deux encadrés côte à côte, « Version A » et « Version B » de la rubrique 1, le texte s'affiche | 1:16 |
| 1:16 | la version A passe en gris, la version B est surlignée | 1:57 |
| 1:57 | la grille d'évaluation, les colonnes 0 à 3 points | 2:26 |
| 2:26 | la rubrique 1 de la fiche de référence en entier, les trois lignes « Choix », « Alternative écartée », « Raison » surlignées une à une | 3:17 |
| 3:17 | le même passage, avec en marge « Alternative de façade : une solution que personne n'aurait choisie » | 3:34 |
| 3:34 | la rubrique 2, puis un rappel de l'exercice 2 du chapitre 02 (les comptes-rendus du soir) | 4:32 |
| 4:32 | la rubrique 3, le tableau de recall@5 de l'exercice 3 du chapitre 02 en incrustation | 5:47 |
| 5:47 | retour sur la grille, les trois premières lignes surlignées | 6:11 |

Sous-titres : vérifier « NoteFlow », « LlmPort », « recall@5 », « Mistral », « idempotence » dans la transcription automatique.
