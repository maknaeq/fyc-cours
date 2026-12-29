# Vidéo : QCM sur les agents, les pièges expliqués

- Durée estimée : environ 3 min 19 (ticket : 4 min, limite FYC : 8 min)
- Intervenant : Timothé Geoffroy, voix seule
- Format : motion design
- Mots : 630
- Place dans le parcours : fin du chapitre 02, après le QCM (la vidéo donne les réponses)
- Issue : FYC-152
- À retenir : le code vérifie, les droits sont dans la requête, certaines erreurs sont silencieuses
- Sources : questions 1, 2, 3, 8, 10 et 11 de `qcm.md`

## Script

[Écran : Titre : « QCM sur les agents : les pièges ». Une ligne : « Faites le QCM avant de regarder »]

Cette vidéo corrige six questions du QCM du chapitre 2, celles où la mauvaise réponse a l'air raisonnable. Faites d'abord le QCM, puis revenez ici. Pour chaque question, on regarde la situation, la réponse qui tente, et la bonne.

[Écran : Question 1. La réponse du modèle : {"titre": "", "echeance": "2026-02-30"}]

Première situation. NoteFlow demande au modèle une sortie structurée, avec un schéma JSON en mode strict. Il reçoit un titre vide et une échéance au 30 février. On a envie de se dire que le mode strict garantit la réponse, donc qu'on peut l'enregistrer.

[Écran : Deux colonnes : « Forme : vérifiée par le schéma » et « Sens : vérifié par votre code ». Les deux valeurs passent la première et échouent à la seconde]

Le schéma garantit seulement la forme. Un titre vide est bien une chaîne de caractères, et le 30 février ressemble bien à une date. C'est à votre code de vérifier que le titre contient quelque chose et que la date existe. Traitez cette sortie comme un formulaire rempli par un utilisateur.

[Écran : Question 2. Le contrat de chercher_notes avec un argument utilisateur_id rempli par le modèle]

Deuxième situation. Un collègue ajoute un identifiant d'utilisateur dans le contrat de l'outil de recherche, pour filtrer les notes. L'intention est bonne, on veut respecter les droits.

[Écran : Le modèle remplit utilisateur_id avec 2 à la place de 1. Les notes d'un autre s'affichent. Puis l'argument est barré et remplacé par la session]

Mais un argument d'outil est rempli par le modèle. Il peut mettre l'identifiant de quelqu'un d'autre, par erreur ou parce qu'un texte piégé le lui demande. Vérifier que c'est un entier ne sert à rien, puisqu'un autre utilisateur a aussi un identifiant entier. Il faut retirer l'argument. L'utilisateur vient de la session, et c'est le code qui le passe à l'outil.

[Écran : Question 3. « Les notes Infra ne doivent jamais apparaître pour l'équipe produit »]

Troisième situation, qui suit la précédente. Les notes du projet Infra ne doivent jamais arriver à un membre de l'équipe produit. On pense à l'écrire dans la consigne, ou à demander à un second modèle de relire la réponse.

[Écran : Trois protections : consigne, relecture par un modèle, filtre dans la requête. Seule la troisième arrête la note avant le modèle]

Une consigne peut être ignorée. Un modèle qui relit peut se tromper, et la note est déjà passée dans le contexte. La seule réponse qui garantit quelque chose est le filtre dans la requête de l'outil. Le modèle ne peut pas répéter une note que la base ne lui a pas renvoyée.

[Écran : Question 8. Ancien modèle d'embeddings pour les notes, nouveau pour la question, 768 nombres des deux côtés]

Quatrième situation. L'équipe change de modèle d'embeddings, sans réindexer les notes. Les deux modèles produisent 768 nombres. On attend une erreur, ou de meilleurs résultats puisque le modèle est présenté comme meilleur.

[Écran : La requête s'exécute sans erreur et renvoie cinq notes sans rapport. Puis une colonne « model » apparaît à côté de chaque vecteur]

En réalité, la requête s'exécute normalement, parce que les tailles correspondent. Mais les notes et la question ne sont plus dans le même espace, donc les résultats n'ont pas de sens. C'est une panne silencieuse. Gardez le nom du modèle avec chaque vecteur, et réindexez tout quand vous changez de modèle.

[Écran : Question 10. L'outil a renvoyé les notes 8 et 12. La réponse cite les notes 8 et 24]

Cinquième situation. La recherche a renvoyé les notes 8 et 12, et le modèle répond en citant la 8 et la 24. Le réflexe est de retirer la citation de la 24 et de garder le reste.

[Écran : La phrase de la réponse qui dépend de la note 24 reste affichée sans source. Elle est barrée, puis « je ne sais pas » s'affiche]

Le problème, c'est que la phrase qui s'appuyait sur la 24 reste dans la réponse, sans source. Le modèle a peut-être inventé cette note, ou ce qu'elle dit. La boucle répond donc qu'elle ne sait pas. Elle n'accepte une réponse que si toutes les notes citées viennent de cette exécution.

[Écran : Question 11. Alice demande la note 31 (projet Infra), Chloé la note 99 (inexistante)]

Dernière situation. Alice demande une tâche liée à la note 31, dans un projet où elle n'a pas accès. Chloé demande la note 99, qui n'existe pas. En bon développeur, on veut deux messages précis : accès refusé pour l'une, introuvable pour l'autre.

[Écran : Les deux demandes reçoivent le même message. En version « deux messages », Alice apprend que la note 31 existe]

Avec deux messages différents, Alice apprend que la note 31 existe. Elle peut essayer des numéros un par un et découvrir ce qu'il y a dans les projets fermés. L'outil renvoie donc exactement le même message dans les deux cas.

[Écran : Récapitulatif en trois lignes : « Le code vérifie », « Les droits dans la requête », « Attention aux erreurs silencieuses »]

Dans ces six questions, trois idées reviennent. Ce que le modèle produit, le code le vérifie. Les droits s'appliquent dans la requête, avec l'utilisateur de la session. Et certaines erreurs ne lèvent aucune exception, comme le changement de modèle, donc il faut les prévoir.

[Écran : Carton : « Refaites les questions ratées, puis relisez la section indiquée »]

Reprenez les questions que vous avez ratées, et relisez la section citée dans leur explication avant de passer à la suite.

Sous-titres : vérifier « NoteFlow », « JSON », « embeddings » et « chercher_notes ».
