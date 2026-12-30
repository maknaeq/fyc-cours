# Vidéo : Résumé, un agent en trois briques

- Durée estimée : environ 1 min 44 (ticket : 2 min 30, limite FYC : 8 min)
- Intervenant : Timothé Geoffroy, voix seule
- Format : motion design
- Mots : 329
- Place dans le parcours : fin du chapitre 02
- Issue : FYC-148
- À retenir : le modèle demande, le code contrôle
- Sources : « Ce qu'il faut retenir » des sections 1.9, 2.7 et 3.9 du chapitre 02

## Script

[Écran : Titre : « Résumé : un agent en trois briques ». Trois blocs : Outils, Boucle, Recherche]

Dans ce chapitre, on a vu comment construire l'assistant de NoteFlow. Il y a trois parties à retenir : les outils, la boucle et la recherche.

[Écran : Bloc Outils. Le modèle envoie « creer_tache » avec ses arguments au code]

D'abord les outils. Le modèle n'exécute rien lui-même. Il demande un appel, avec le nom de l'outil et les arguments, et c'est votre code qui décide quoi faire de cette demande.

[Écran : Trois contrôles cochés l'un après l'autre : arguments, droits, exécution]

Le code vérifie les arguments, il vérifie que l'utilisateur a le droit, et seulement après il exécute. L'utilisateur vient de la session, pas d'un argument écrit par le modèle.

[Écran : Deux outils : « executer_sql » barré, « chercher_notes » gardé]

Donnez aussi des outils limités. Un outil qui cherche des notes, c'est plus sûr qu'un outil qui lance n'importe quelle requête avec une consigne pour le retenir.

[Écran : Bloc Boucle. Modèle, outil, résultat, puis retour au modèle]

Ensuite la boucle. On appelle le modèle, et tant qu'il demande un outil, on l'exécute, on lui renvoie le résultat et on le rappelle. Quand il répond avec du texte, c'est fini.

[Écran : Sorties de la boucle : réponse, plafond d'étapes, budget de tokens, attente de confirmation]

Il faut aussi prévoir les autres sorties. Un plafond d'étapes et un budget de tokens évitent qu'il tourne sans fin. Et avant d'écrire quelque chose, comme créer une tâche, la boucle s'arrête et attend que l'utilisateur confirme.

[Écran : Une question « workflow ou agent ? » avec les deux réponses]

Et avant de faire un agent, demandez-vous si vous pouvez écrire les étapes à l'avance. Si oui, un workflow suffit.

[Écran : Bloc Recherche. Les notes passent dans le modèle d'embeddings, puis dans pgvector]

La dernière partie, c'est la recherche. Le modèle ne connaît pas vos notes, donc on va les chercher et on les lui donne. On peut chercher par les mots, ou par le sens avec des embeddings.

[Écran : Tableau : plein texte 0,70, vectoriel 0,80 (recall@5 moyen du TP)]

On mesure les deux avec le recall. Dans le TP, on obtient 0,70 en plein texte et 0,80 en vectoriel. La recherche par le sens fait mieux en moyenne, mais elle ne gagne pas sur toutes les questions.

[Écran : Le filtre des droits dans le WHERE. Puis un seuil qui écarte des notes trop éloignées]

Les droits se mettent dans le WHERE de la requête. Et une recherche vectorielle renvoie toujours quelque chose, même quand aucune note ne répond. C'est à l'application de mettre un seuil.

[Écran : Les trois blocs assemblés : la boucle appelle l'outil chercher_notes]

Quand on met tout ensemble, la recherche devient un outil, chercher_notes, que la boucle appelle quand le modèle en a besoin.

Sous-titres : vérifier « NoteFlow », « tokens », « embeddings », « pgvector » et « chercher_notes ».
