# Vidéo : QCM sur les agents, les pièges expliqués

- Durée estimée : environ 2 min 21 (ticket : 4 min, limite FYC : 8 min)
- Intervenant : Timothé Geoffroy, voix seule
- Format : motion design
- Mots : 446
- Place dans le parcours : fin du chapitre 02, après le QCM (la vidéo donne les réponses)
- Issue : FYC-152
- À retenir : le code vérifie ce que le modèle produit, les droits sont dans la requête
- Sources : questions 1, 2, 3, 8, 10 et 11 de `qcm.md`

## Script

[Écran : Titre : « QCM sur les agents : les pièges ». Une ligne : « Faites le QCM avant de regarder »]

Je reprends six questions du QCM du chapitre 2. Si vous ne l'avez pas encore fait, faites-le d'abord, parce que je donne les réponses.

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

[Écran : Question 8. Ancien modèle d'embeddings pour les notes, nouveau pour la question, 768 nombres des deux côtés]

Pour les embeddings, on change de modèle sans réindexer les notes. Les deux modèles produisent des vecteurs de 768 nombres.

[Écran : La requête s'exécute sans erreur et renvoie cinq notes sans rapport. Puis une colonne « model » apparaît à côté de chaque vecteur]

Comme la taille est la même, pgvector ne renvoie aucune erreur. Sauf que les notes ont été vectorisées avec l'ancien modèle et la question avec le nouveau, donc les résultats n'ont aucun rapport. Il faut réindexer toutes les notes, et garder le nom du modèle à côté de chaque vecteur.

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
