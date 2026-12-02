# Vidéo : pgvector et la mesure du recall

- Durée cible : environ 4 min 30 (budget de 6 min dans `livrables/scenarisation.md` et `livrables/budget-video.md`, limite FYC : 8 min). Durée réelle à relever sur le fichier monté.
- Intervenant : Erwin Gossin, voix sur un screencast du terminal (`psql` dans le conteneur `fyc-pgvector`). Face caméra facultative : au choix de l'intervenant. Ton : celui d'un collègue qui montre ce qu'il lance, sans effet de présentation.
- Format : un seul terminal plein écran, police de 18 pt au moins, thème contrasté. Actions et incrustations entre crochets, elles ne se lisent pas.
- Mots : 610 mots parlés (140 mots par minute), soit 4 min 29 avec un silence de 8 secondes (le pari). Longueur moyenne des phrases : 10.7 mots, la plus longue en compte 22.
- Séquence et issue : S2.3, FYC-120 (parent FYC-105).
- Place dans le parcours : au milieu de S2.3, entre le support écrit (sections 3.1 à 3.9 du chapitre 02, 15 min) et l'étape « construire » (le dossier `tp-s2-3` et l'exercice 3, 24 min). L'apprenant vient de lire le plein texte, les embeddings, pgvector en recherche exacte, les droits dans le `WHERE`, la définition du recall@5 (avec un seul exemple, la question « note supprimée ») et l'encart sur l'index HNSW. Il connaît PHP et Laravel, pas la recherche. Il fait la mesure lui-même juste après, sur cinq autres questions : la vidéo ne donne donc aucun des chiffres de l'exercice 3.
- Ce que le spectateur doit retenir : on ne choisit pas une recherche à vue de nez. On écrit les questions et les notes attendues avant de chercher, on mesure sur plusieurs questions, et on remesure à chaque changement, index compris.
- Ce que la vidéo apporte que le texte ne dit pas : voir la mesure se faire sur des questions nouvelles, et voir qu'une recherche d'apparence correcte rate une note. Elle ne redit pas les définitions du support.
- Sources : les affirmations sur l'index viennent du README de pgvector 0.8.7 (rubrique « Indexing » : la recherche exacte donne un recall parfait, un index approximatif « trades some recall for speed » et change les résultats ; rubrique sur les requêtes qui n'utilisent pas l'index : sur une petite table un parcours complet peut être plus rapide, et `SET LOCAL enable_seqscan = off` incite le planificateur à prendre l'index) et de la documentation de PostgreSQL 18 (19.7.1, `enable_seqscan` « décourage » le parcours séquentiel). Entrées dans `livrables/bibliographie.md`. Tous les chiffres montrés (recall, rangs, plans d'exécution) viennent d'une exécution réelle sur le jeu de 26 notes : voir « À faire au tournage ».

## Script

[Écran : Terminal, psql connecté à la base noteflow. On tape `SELECT id, texte, pertinentes FROM questions WHERE id >= 7;` : trois lignes s'affichent, avec les notes attendues.]

Ici, dans la base de NoteFlow, j'ai trois questions. Pour chacune, j'ai écrit la liste des notes qui y répondent. Je l'ai fait en lisant les notes, avant de lancer la moindre recherche. Après, on juge ce qu'on voit pour se donner raison. Alors, regardons la dernière, celle qui demande si on peut lire une note sans avoir de compte. Deux notes y répondent, la spécification du partage, la 13, et la définition du lien de partage dans le glossaire, la 25.

[Écran : Même écran, la ligne de la question 9 entourée, avec ses notes attendues `{13,25}`.]

On a deux recherches, celle par les mots et celle par le sens. Laquelle retrouve les deux notes dans ses cinq premières ? Mettez la vidéo en pause et pariez.

[Silence : 8 secondes, l'écran reste sur la question]

[Écran : Terminal : `\i /tmp/mesure-video.sql`. Deux tableaux s'affichent, le premier pour les mots, le second pour le sens. On entoure la ligne 9 de chacun.]

Voilà. On lance la mesure sur les trois questions, d'abord avec les mots, puis avec le sens. Pour la question 9, les mots renvoient la 13 et la 25 dans leurs cinq premières : le recall@5 vaut 1. Le sens renvoie la 13, mais pas la 25 : une note attendue sur deux, donc 0,5. Si vous aviez parié sur le sens, c'est raté, et ce n'est pas grave : il n'est pas meilleur à tous les coups, et c'est justement ce qu'on veut voir. Regardez ses cinq notes. À vue de nez, on aurait pu s'en contenter, puisque la bonne est en tête. C'est la liste écrite d'avance qui montre qu'il en manque une.

[Écran : Terminal : `\i /tmp/rangs-video.sql`. On entoure la note 25 (rang 2 pour les mots, rang 7 pour le sens), puis la note 17 de la question 8 (rang 17, rang 6).]

Maintenant, regardons où se range cette note 25. Elle est deuxième pour les mots, et septième pour le sens. Elle est juste derrière la barre des cinq, et le recall@5 ne compte pas ce qui est derrière. La question 8 demande comment éviter les doublons quand le client renvoie une note. Les deux recherches trouvent la 19 et ratent la 17, le brouillon du mode hors ligne. Pour le sens, elle est sixième. Pour les mots, elle est dix-septième. Et pour la question 7, sur l'export PDF, les deux recherches réussissent.

[Écran : Retour sur les deux tableaux de mesure. On entoure les deux moyennes, 0,83 puis 0,67.]

Au total, les mots font 0,83 et le sens 0,67. Sur ces trois questions, les mots gagnent. Mais regardez ce que ça pèse : une seule note de plus ou de moins déplace la moyenne de 0,17. Trois questions suffisent pour voir qu'une recherche a un trou, pas pour dire laquelle est la meilleure. D'accord ? Et ces chiffres sont à moi. Au TP, vous mesurerez sur cinq autres questions, et vous aurez les vôtres.

[Écran : Terminal : `CREATE INDEX ON note_embeddings USING hnsw (embedding vector_cosine_ops);` puis réponse `CREATE INDEX`.]

Il reste une dernière chose, l'index. On entend souvent qu'il faut en mettre un pour que ce soit rapide. Voyons ce que ça change ici. Je crée un index HNSW sur les vecteurs.

[Écran : Terminal : `EXPLAIN SELECT note_id FROM note_embeddings ORDER BY embedding <=> (SELECT embedding FROM questions WHERE id = 9) LIMIT 5;` On entoure la ligne `Seq Scan on note_embeddings`.]

Et je demande à PostgreSQL comment il va chercher. Il lit les vingt-six lignes une par une, c'est le Seq Scan, et il ignore l'index. Il estime que c'est moins cher que de passer par l'index, pour si peu de notes.

[Écran : Terminal : `SET enable_seqscan = off;` puis le même `EXPLAIN` : on entoure `Index Scan using note_embeddings_embedding_idx`. Puis le `SELECT` sans `EXPLAIN` : 13, 14, 7, 17, 16.]

Alors je lui interdis la lecture ligne à ligne, et là, il prend l'index. Je relance la recherche pour la question 9 : la 13, la 14, la 7, la 17 et la 16. Ce sont exactement les mêmes cinq notes que sans index. Ici, l'index ne change pas le résultat, et PostgreSQL n'en voulait même pas.

[Écran : Fond uni, une ligne de texte : « On mesure avant. On remesure après. »]

Avec beaucoup plus de notes, c'est autre chose : l'index accélère la recherche, mais il la rend approximative, et vous pouvez perdre une bonne note au passage. Donc la règle ne change pas. On mesure d'abord. Puis on remesure chaque fois qu'on touche à la recherche : un index, un autre modèle d'embeddings, un autre découpage des notes.

[Écran : Carton : « TP S2.3 : dossier tp-s2-3, README, exercice 3 ».]

Voilà pour la mesure. Maintenant, à vous : ouvrez le dossier tp-s2-3, écrivez l'indexation des notes, puis faites l'exercice 3, qui reprend ce calcul sur cinq autres questions.

## Plan de montage

À recaler sur la première prise. Les temps sont calculés à 140 mots par minute, plus le silence du pari.

| Temps | Plan | Écran |
|-------|------|-------|
| 0:00 | Screencast | Terminal, psql connecté à la base noteflow. On tape `SELECT id, texte, pertinentes FROM questions WHERE id >= 7;` : trois lignes s'affichent, avec les notes attendues. |
| 0:35 | Screencast | Même écran, la ligne de la question 9 entourée, avec ses notes attendues `{13,25}`. |
| 0:56 | Screencast | Terminal : `\i /tmp/mesure-video.sql`. Deux tableaux s'affichent, le premier pour les mots, le second pour le sens. On entoure la ligne 9 de chacun. |
| 1:45 | Screencast | Terminal : `\i /tmp/rangs-video.sql`. On entoure la note 25 (rang 2 pour les mots, rang 7 pour le sens), puis la note 17 de la question 8 (rang 17, rang 6). |
| 2:24 | Screencast | Retour sur les deux tableaux de mesure. On entoure les deux moyennes, 0,83 puis 0,67. |
| 2:56 | Screencast | Terminal : `CREATE INDEX ON note_embeddings USING hnsw (embedding vector_cosine_ops);` puis réponse `CREATE INDEX`. |
| 3:10 | Screencast | Terminal : `EXPLAIN SELECT note_id FROM note_embeddings ORDER BY embedding <=> (SELECT embedding FROM questions WHERE id = 9) LIMIT 5;` On entoure la ligne `Seq Scan on note_embeddings`. |
| 3:28 | Screencast | Terminal : `SET enable_seqscan = off;` puis le même `EXPLAIN` : on entoure `Index Scan using note_embeddings_embedding_idx`. Puis le `SELECT` sans `EXPLAIN` : 13, 14, 7, 17, 16. |
| 3:52 | Carton | Fond uni, une ligne de texte : « On mesure avant. On remesure après. » |
| 4:17 | Carton | Carton : « TP S2.3 : dossier tp-s2-3, README, exercice 3 ». |

Durée totale calculée : 4 min 29.

Sous-titres : mots à vérifier dans la transcription automatique : NoteFlow, PostgreSQL, pgvector, HNSW, embeddings, « recall@5 » (dit « recall at five »), « Seq Scan », tp-s2-3, 0,83, 0,67 et 0,17.

## À faire au tournage

Ces chiffres ont été mesurés sur le serveur de l'agent, pas sur la machine de tournage : PostgreSQL 18.6, pgvector 0.8.7, Ollama 0.40.19 sur processeur, `embeddinggemma`, PHP 8.5.4 en ligne de commande. Les commandes Docker et PowerShell ci-dessous n'ont pas été exécutées.

1. **Prérequis.** Le TP S2.3 est fait dans la base de tournage (`notes` avec `tsv`, `note_embeddings`, table `questions` avec les numéros 1 à 6, voir `tp-s2-3/README.md` et l'exercice 3), et Ollama répond avec `embeddinggemma`.
2. **Charger les trois questions de la vidéo** (numéros 7 à 9, hors exercice). Depuis le dossier `cours/02-construire-un-agent/videos/s2-3-preparation` :

   ```powershell
   docker run --rm --add-host=host.docker.internal:host-gateway `
     -e OLLAMA_URL=http://host.docker.internal:11434 `
     -v "${PWD}:/app" -w /app php:8.5-cli php questions-video.php

   docker cp questions-video.sql fyc-pgvector:/tmp/questions-video.sql
   docker cp mesure-video.sql fyc-pgvector:/tmp/mesure-video.sql
   docker cp rangs-video.sql fyc-pgvector:/tmp/rangs-video.sql
   docker exec fyc-pgvector psql -U noteflow -d noteflow -v ON_ERROR_STOP=1 -f /tmp/questions-video.sql
   docker exec -it fyc-pgvector psql -U noteflow -d noteflow
   ```

   Le script supprime d'abord les questions de numéro 7 et plus : on peut le relancer. Les notes attendues de ces trois questions ont été écrites avant la moindre recherche (notes attendues : 11 et 18 pour l'export PDF, 19 et 17 pour les doublons, 13 et 25 pour la lecture sans compte).
3. **Pendant la prise**, dans `psql` : `\i /tmp/mesure-video.sql`, puis `\i /tmp/rangs-video.sql`, puis l'index (les trois commandes sont dans le script, à l'écran). Pour recommencer une prise : `DROP INDEX note_embeddings_embedding_idx;` et `RESET enable_seqscan;`.
4. **Valeurs à confirmer à la première prise** (mesurées sur le serveur de l'agent) :
   - recall@5 des mots : question 7 = 1, question 8 = 0,5, question 9 = 1, moyenne 0,83 ;
   - recall@5 du sens : question 7 = 1, question 8 = 0,5, question 9 = 0,5, moyenne 0,67 ;
   - rangs : note 25 au rang 2 (mots) et 7 (sens) ; note 17 au rang 17 (mots) et 6 (sens) ;
   - cinq premières du sens pour la question 9 : 13, 14, 7, 17, 16, avec et sans index ;
   - sans l'index forcé, le plan montre `Seq Scan on note_embeddings` (26 lignes) ; avec `SET enable_seqscan = off`, `Index Scan using note_embeddings_embedding_idx`.
5. **Si une valeur diffère sur la machine de tournage, corrige le script, pas la prise.** Les notes 25 (rang 7) et 17 (rang 6) sont juste au bord des cinq premières : avec un autre processeur ou un autre pilote, un voisin peut passer devant et changer le recall de la question 9 ou 8. Les similarités de `embeddinggemma` varient aussi au quatrième chiffre. Si le recall change, les phrases sur la question 9, les rangs et les moyennes (0,83, 0,67, 0,17) sont à refaire.
6. **Si la prise dépasse la cible**, coupe en premier le passage sur la question 8 (les rangs de la note 17), puis la phrase « Regardez ses cinq notes… » : le pari et l'index tiennent sans elles.
7. **Le plan d'exécution** : le nom de l'index (`note_embeddings_embedding_idx`) est celui que PostgreSQL donne quand on ne nomme pas l'index. Si on le nomme, change-le dans le script et dans la commande de remise à zéro.

Le texte du support (`cours.md`, section 3) ne renvoie pas à cette vidéo : à ajouter pour que l'apprenant sache quand la regarder.
