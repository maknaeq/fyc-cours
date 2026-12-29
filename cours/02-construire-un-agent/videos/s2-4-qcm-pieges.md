# Vidéo : QCM sur les agents, les pièges expliqués

- Durée estimée : environ 3 min 33 (ticket : 4 min, limite FYC : 8 min)
- Intervenant : Timothé Geoffroy, voix seule
- Format : motion design
- Mots : 673
- Place dans le parcours : fin du chapitre 02, après le QCM (la vidéo donne les réponses)
- Issue : FYC-152
- À retenir : le code vérifie ce que le modèle produit, les droits sont dans la requête
- Sources : questions 1, 2, 3, 5, 6, 8, 9, 10 et 11 de `qcm.md`

## Script

[Écran : Titre : « QCM sur les agents : les pièges ». Une ligne : « Faites le QCM avant de regarder »]

Je reprends neuf questions du QCM du chapitre 2. Si vous ne l'avez pas encore fait, faites-le d'abord, parce que je donne les réponses.

[Écran : Question 1. La réponse du modèle : {"titre": "", "echeance": "2026-02-30"}]

Dans la première, NoteFlow demande une sortie structurée au modèle, en mode strict. Il reçoit un titre vide et une échéance au 30 février. Est-ce qu'on peut enregistrer ça ?

[Écran : Deux colonnes : « Forme : vérifiée par le schéma » et « Sens : vérifié par votre code ». Les deux valeurs passent la première et échouent à la seconde]

Non. Le mode strict vérifie que la réponse respecte le schéma, et elle le respecte : le titre est une chaîne, la date a la bonne forme. Mais il ne sait pas que le 30 février n'existe pas. C'est à votre code de le vérifier, comme pour un formulaire.

[Écran : Question 2. Le contrat de chercher_notes avec un argument utilisateur_id rempli par le modèle]

Ensuite, un collègue ajoute un argument utilisateur_id à l'outil chercher_notes, pour filtrer les notes selon les droits.

[Écran : Le modèle remplit utilisateur_id avec 2 à la place de 1. Les notes d'un autre s'affichent. Puis l'argument est barré et remplacé par la session]

Le souci, c'est que les arguments d'un outil sont remplis par le modèle. Il peut mettre l'identifiant d'un autre utilisateur, et vérifier que c'est un entier n'y change rien. Donc on enlève l'argument. L'utilisateur est déjà connu par la session, et c'est le code qui le passe à l'outil.

[Écran : Question 3. « Les notes Infra ne doivent jamais apparaître pour l'équipe produit »]

La question suivante porte aussi sur les droits. Les notes du projet Infra ne doivent jamais apparaître pour l'équipe produit.

[Écran : Trois protections : consigne, relecture par un modèle, filtre dans la requête. Seule la troisième arrête la note avant le modèle]

Vous pouvez l'écrire dans la consigne, mais le modèle peut l'ignorer. Vous pouvez faire relire la réponse par un second modèle, mais il peut se tromper, et la note est déjà dans le contexte. Il faut filtrer dans la requête de l'outil. Comme ça, le modèle ne reçoit jamais la note.

[Écran : Question 5. Le journal montre trois fois le même appel à chercher_notes, puis StepLimit. Le plafond est à 5]

Cette fois, le plafond est à 5 étapes. Dans le journal, on voit trois fois le même appel à chercher_notes, puis l'agent s'arrête sur StepLimit.

[Écran : Le résultat de l'outil s'affiche : une liste vide, sans explication. Un plafond passé à 20 montre seulement plus d'appels identiques]

On pourrait monter le plafond à 20, mais le modèle ferait juste plus de fois la même chose, et ça coûterait plus cher. Regardez d'abord ce que l'outil a renvoyé. Si c'est une liste vide sans explication, le modèle ne sait pas quoi en faire, et il recommence.

[Écran : Question 6. La consigne « Demande toujours confirmation », et une tâche créée sans clic]

Autre cas, la consigne dit de toujours demander confirmation avant de créer une tâche. Pendant un essai, une tâche est quand même créée sans que personne ait cliqué.

[Écran : L'outil creer_tache est marqué RequiresApproval. La boucle s'arrête, un bouton « Confirmer » apparaît, puis la tâche est créée]

Écrire la consigne en majuscules ou prendre un plus gros modèle, ça réduit peut-être le risque, sans l'empêcher. Il faut marquer l'outil avec RequiresApproval. La boucle n'exécute plus l'outil, elle enregistre l'action et elle s'arrête. La tâche est créée seulement après le clic.

[Écran : Question 8. Ancien modèle d'embeddings pour les notes, nouveau pour la question, 768 nombres des deux côtés]

Pour les embeddings, on change de modèle sans réindexer les notes. Les deux modèles produisent des vecteurs de 768 nombres.

[Écran : La requête s'exécute sans erreur et renvoie cinq notes sans rapport. Puis une colonne « model » apparaît à côté de chaque vecteur]

Comme la taille est la même, pgvector ne renvoie aucune erreur. Sauf que les notes ont été vectorisées avec l'ancien modèle et la question avec le nouveau, donc les résultats n'ont aucun rapport. Il faut réindexer toutes les notes, et garder le nom du modèle à côté de chaque vecteur.

[Écran : Question 9. La recherche renvoie 4, 11, 2, 30, 15, 8. Les notes pertinentes sont 11, 8, 30 et 5]

Maintenant un calcul. La recherche renvoie les notes 4, 11, 2, 30, 15 et 8, dans cet ordre. Les notes pertinentes sont la 11, la 8, la 30 et la 5. On cherche le recall@5.

[Écran : Les cinq premières sont entourées, 11 et 30 surlignées. 2 / 4 = 0,5]

On ne garde que les cinq premières, donc la 8 ne compte pas, elle est sixième. Il reste la 11 et la 30, soit deux notes sur les quatre pertinentes : 0,5. L'erreur courante est de diviser par 5. On divise par le nombre de notes pertinentes.

[Écran : Question 10. L'outil a renvoyé les notes 8 et 12. La réponse cite les notes 8 et 24]

Autre cas : l'outil a renvoyé les notes 8 et 12, et le modèle cite la 8 et la 24.

[Écran : La phrase de la réponse qui dépend de la note 24 reste affichée sans source. Elle est barrée, puis « je ne sais pas » s'affiche]

Retirer la citation de la 24 ne suffit pas, parce que la phrase qui s'appuyait dessus reste dans la réponse. Ici, la boucle répond qu'elle ne sait pas.

[Écran : Question 11. Alice demande la note 31 (projet Infra), Chloé la note 99 (inexistante)]

Dernière question. Alice demande une tâche sur la note 31, qui est dans un projet où elle n'a pas accès. Chloé demande la note 99, qui n'existe pas.

[Écran : Les deux demandes reçoivent le même message. En version « deux messages », Alice apprend que la note 31 existe]

L'outil renvoie le même message aux deux. Si Alice recevait « accès refusé », elle saurait que la note 31 existe.

[Écran : Récapitulatif en trois lignes : « Le code vérifie », « Les droits dans la requête », « Attention aux erreurs silencieuses »]

Ce qui revient dans ces questions, c'est que le modèle peut se tromper sur ce qu'il produit. Donc on vérifie dans le code, et on met les droits dans la requête.

[Écran : Carton : « Refaites les questions ratées, puis relisez la section indiquée »]

Si vous avez raté une question, son explication indique la section à relire.

Sous-titres : vérifier « NoteFlow », « JSON », « embeddings » et « chercher_notes ».
