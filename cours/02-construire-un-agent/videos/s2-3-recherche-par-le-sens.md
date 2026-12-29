# Vidéo : Retrouver la bonne note, comment marche la recherche par le sens

- Durée estimée : environ 1 min 30 (ticket : 3 min, limite FYC : 8 min)
- Intervenant : Timothé Geoffroy, voix seule
- Format : motion design
- Mots : 285
- Place dans le parcours : S2.3, avec la section 3 du support, avant la vidéo sur le recall
- Issue : FYC-142
- À retenir : indexer, chercher avec le même modèle, filtrer dans la requête
- Sources : sections 3.1, 3.3 et 3.4 du chapitre 02

## Script

[Écran : Animation : une liste de 26 notes, puis la question « Qu'a-t-on décidé pour la base de données ? »]

Dans NoteFlow, un utilisateur demande ce qu'on a décidé pour la base de données. La réponse est dans une note parmi 26, et le modèle ne l'a jamais lue. Il faut donc retrouver la bonne note et la lui donner.

[Écran : La note « Décision : choix de PostgreSQL plutôt que MongoDB » est mise en avant. « base de données » et « PostgreSQL » sont surlignés]

La note qui répond s'appelle « choix de PostgreSQL plutôt que MongoDB ». Une recherche par mots compare les mots, et « base de données » n'est pas « PostgreSQL ». On veut pouvoir chercher par le sens.

[Écran : Titre « 1. Indexer ». Une note entre dans un bloc « modèle d'embeddings » et ressort en liste de nombres]

Pour ça, on commence par indexer. Chaque note passe dans un modèle d'embeddings, qui la transforme en une liste de nombres. Cette liste s'appelle un vecteur. Deux textes de sens proche donnent des vecteurs proches.

[Écran : Les 26 vecteurs se rangent dans un bloc « PostgreSQL + pgvector »]

On range ces vecteurs dans PostgreSQL, avec l'extension pgvector. On le fait une fois, puis à chaque note ajoutée ou modifiée.

[Écran : Titre « 2. Chercher ». La question passe dans le même bloc modèle, puis son vecteur se place au milieu des points des notes]

Ensuite, on cherche. La question passe dans le même modèle et devient un vecteur à son tour. C'est obligatoire, parce que les nombres de deux modèles différents ne se comparent pas.

[Écran : Les cinq points les plus proches s'allument. La note PostgreSQL est en tête]

pgvector compare ce vecteur à ceux des notes et renvoie les cinq plus proches. Ici, la note sur PostgreSQL arrive en tête.

[Écran : Titre « 3. Filtrer ». Deux utilisateurs, Alice et Bruno. Le projet Infra est verrouillé pour Alice]

Il reste les droits. Alice n'a pas accès au projet Infra, Bruno oui. Si la recherche regarde toutes les notes, Alice peut recevoir une note qu'elle n'a pas le droit de lire.

[Écran : Un bloc « WHERE : projets de l'utilisateur » s'applique avant le classement. Les notes Infra disparaissent pour Alice]

On met donc le filtre dans la requête SQL, dans le WHERE. La recherche se fait seulement parmi les notes qu'Alice peut lire. Une note interdite n'est jamais renvoyée, donc elle n'arrive jamais jusqu'au modèle.

[Écran : Les trois étapes côte à côte : Indexer, Chercher, Filtrer]

Retenez les trois étapes. On indexe les notes, on cherche avec le même modèle, et on filtre par les droits dans la requête.

[Écran : Carton : « Support S2.3, sections 3.3 et 3.4 »]

Pour voir les requêtes, ouvrez les sections 3.3 et 3.4 du support.

Sous-titres : vérifier « NoteFlow », « embeddings », « pgvector » et « WHERE ».
