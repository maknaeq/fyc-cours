# Vidéo : Correction du cas pratique, partie 1

- Durée estimée : entre 5:43 et 7:15 (140 à 110 mots par minute, pauses comprises ; limite FYC : 8 min), à relever sur la vidéo montée.
- Intervenant : Quentin Bauduin, en facecam. Il ne contrôle pas son ordinateur pendant la prise.
- Format : facecam et animations ajoutées au montage, qui illustrent ce que dit la voix. Les indications entre crochets ne se lisent pas.
- Mots : 787
- Place dans le parcours : séquence S5.3, juste après le cas pratique. L'apprenant a rédigé et déposé sa fiche d'architecture de NoteFlow. Il connaît la grille. Il a la fiche de référence sous les yeux (corrigé). Il regarde la partie 1 (rubriques 1 à 3), puis la partie 2 (rubriques 4 à 6), puis passe le test final.
- Ce que le spectateur doit retenir : une fiche d'architecture se juge à ce qu'elle justifie, pas à ce qu'elle décrit : pour chaque rubrique, un choix, une alternative réaliste et une raison appuyée sur un fait.
- Sources : `cours/05-mise-en-production/cas-pratique.md` (fiche de référence commentée, grille, erreurs fréquentes) ; corrigé de l'exercice 3 du chapitre 02 (`exercices.md`) pour les mesures de recall ; entrée Mistral de `livrables/bibliographie.md` pour les prix.

## Script

[Facecam, puis animation : la fiche d'architecture de NoteFlow et ses six rubriques]

Dans le cas pratique, vous deviez écrire la fiche d'architecture de NoteFlow, pour convaincre un responsable technique de valider vos choix. On va la corriger ensemble, en deux vidéos. Dans celle-ci, on voit les trois premières rubriques : l'architecture, le choix d'un agent, et la recherche dans les notes. Si vous n'avez pas encore écrit votre fiche, mettez en pause et revenez après, la correction vous servira beaucoup plus.

[Animation : deux encadrés côte à côte, « Version A » et « Version B », le texte s'affiche]

Avant de regarder les rubriques, je veux vous montrer l'erreur la plus fréquente. Voici deux façons de répondre à la première. Version A : « Nous avons utilisé un port, trois adaptateurs, et nous avons écrit l'adaptateur nous-mêmes. » Version B : « Le cœur métier ne connaît qu'un port. Nous avons écarté le Laravel AI SDK comme dépendance directe, parce que ses types se répandraient dans les cas d'usage. » Mettez-vous à la place du responsable technique : laquelle des deux vous aide à prendre une décision ?

[Pause de 6 secondes]

[Animation : la version A passe en gris, la version B est surlignée]

C'est la B. Pourtant, les deux parlent du même code. La version A décrit : elle dit ce qui existe. La version B justifie : elle dit ce que vous avez refusé, et pourquoi. Avec elle, le responsable peut être d'accord ou pas, parce qu'il voit votre argument.

[Animation : la grille, les trois critères « Choix », « Alternative écartée », « Raison », puis la plus basse des trois notes entourée]

C'est aussi ce qu'évalue la grille. Pour chaque rubrique, on attend trois éléments : un choix, une alternative que vous auriez vraiment pu prendre, et une raison qui s'appuie sur un fait, comme une mesure, un test ou un coût. Chacun est noté sur trois, et vous gardez la note la plus basse. Donc si la raison manque, la rubrique vaut zéro, même avec un choix très bien écrit.

[Animation : la rubrique 1, les trois lignes « Choix », « Alternative écartée », « Raison » se remplissent]

On applique ça à la première rubrique, l'architecture. Le choix, c'est un port, LlmPort, avec trois adaptateurs : Mistral en ligne, Ollama en local, et une doublure pour les tests. L'alternative écartée, c'est d'utiliser directement le Laravel AI SDK dans le cœur métier. Et la raison, c'est qu'on dépendrait de ses types partout, et qu'il faudrait passer par lui pour changer de fournisseur ou tester sans réseau.

Une bonne réponse dit aussi ce que le choix coûte. Ici, il y a plus de code à écrire. Mais rien n'empêche d'ajouter plus tard un quatrième adaptateur qui utilise le SDK, donc on peut revenir en arrière en changeant un seul endroit. Pour moi, c'est ce genre de précision qui rend une fiche crédible.

[Animation : « Nous avons écarté une solution sans IA » apparaît puis se barre]

Attention aussi à l'alternative que vous citez. Si vous écrivez « nous avons écarté une solution sans IA », ça ne compte pas vraiment, parce que personne n'y avait pensé pour ce projet. Choisissez plutôt une solution qui vous a fait hésiter.

[Animation : à gauche une question libre et des outils qui s'enchaînent, à droite les trois étapes du traitement du soir]

Dans la deuxième rubrique, il fallait expliquer pourquoi NoteFlow utilise un agent. Le piège, c'est de vouloir en mettre un partout. Pour l'assistant, l'agent se justifie : l'utilisateur pose une question libre, et on ne sait pas à l'avance quels outils il faudra utiliser.

Pour le traitement des comptes-rendus, le soir, c'est différent. Le modèle sert à repérer les actions dans le texte. Mais ensuite, vérifier qu'une date est valide ou qu'une tâche n'existe pas déjà, ce sont des règles fixes, et le code les applique mieux qu'un modèle. Donc un workflow suffit, c'est-à-dire des étapes fixées à l'avance dans le code.

Et même quand on choisit un agent, il faut dire ce qui le limite : un nombre d'étapes maximum, un budget de tokens, et une confirmation de l'utilisateur avant de créer une tâche.

[Animation : le tableau de recall@5, 0,70 en plein texte et 0,80 en vectoriel, puis la question 5]

La troisième rubrique porte sur la recherche dans les notes. En séance 2, vous avez comparé la recherche plein texte et la recherche vectorielle avec le recall à cinq, c'est-à-dire la part des bonnes notes qu'on retrouve dans les cinq premiers résultats. On obtenait zéro virgule sept en plein texte, et zéro virgule huit en vectoriel.

On pourrait se dire que le vectoriel gagne et ne garder que lui. Mais on n'a que cinq questions, et l'écart revient à une demi-note sur une seule d'entre elles. Donc ça ne prouve rien. Par contre, les deux recherches ne se trompent pas au même endroit. Sur la question cinq, le plein texte retrouve une des bonnes notes, et le vectoriel n'en retrouve aucune. C'est une bonne raison de garder les deux.

[Animation : une question sans rapport avec les notes, cinq résultats quand même, puis un seuil à 0,2 qui les écarte]

Il y avait aussi un problème à repérer. Quand on pose une question qui n'a aucun rapport avec les notes, la recherche vectorielle renvoie quand même cinq résultats. Donc il faut fixer un seuil de ressemblance, ici autour de zéro virgule deux, en dessous duquel on considère qu'on n'a rien trouvé.

[Facecam, puis animation : les rubriques 1 à 3 se cochent]

Avant de passer à la suite, reprenez vos trois premières rubriques. Vérifiez que chacune a un choix, une vraie alternative et une raison appuyée sur un fait, et complétez ce qui manque. Dans la deuxième vidéo, on corrige la résilience et le coût, la sécurité, et la mise en production.

## Plan de montage

Repères calculés à 125 mots par minute, à recaler sur la première prise.

| Début | Plan | Fin |
|---|---|---|
| 0:00 | Facecam, puis animation : la fiche d'architecture de NoteFlow et ses six rubriques | 0:33 |
| 0:33 | Animation : deux encadrés côte à côte, « Version A » et « Version B », le texte s'affiche | 1:18 |
| 1:18 | Animation : la version A passe en gris, la version B est surlignée | 1:40 |
| 1:40 | Animation : la grille, les trois critères « Choix », « Alternative écartée », « Raison », puis la plus basse des trois notes entourée | 2:12 |
| 2:12 | Animation : la rubrique 1, les trois lignes « Choix », « Alternative écartée », « Raison » se remplissent | 3:10 |
| 3:10 | Animation : « Nous avons écarté une solution sans IA » apparaît puis se barre | 3:30 |
| 3:30 | Animation : à gauche une question libre et des outils qui s'enchaînent, à droite les trois étapes du traitement du soir | 4:33 |
| 4:33 | Animation : le tableau de recall@5, 0,70 en plein texte et 0,80 en vectoriel, puis la question 5 | 5:35 |
| 5:35 | Animation : une question sans rapport avec les notes, cinq résultats quand même, puis un seuil à 0,2 qui les écarte | 6:00 |
| 6:00 | Facecam, puis animation : les rubriques 1 à 3 se cochent | 6:24 |

Sous-titres : vérifier « NoteFlow », « LlmPort », « recall@5 », « Mistral » et « Ollama » dans la transcription automatique.

## À faire au tournage et au montage

- Reprendre dans les animations les textes de la grille et du corrigé de `cas-pratique.md`, et le tableau de recall@5 du corrigé de l'exercice 3 du chapitre 02. Si le corrigé change, corriger le script.
- Le texte des versions A et B s'affiche en entier, au rythme de la lecture.
- « recall à cinq » à l'oral, « recall@5 » à l'écran.
- Non chronométré à voix haute : à faire à la première prise.
- Code, commandes et textes animés : police 18 pt au moins, chaque élément calé sur le mot qui le nomme.
