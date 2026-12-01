# S2.3 : matériel du TP « indexer, interroger, mesurer »

Dossier de la séquence S2.3 (45 min : 15 min de support écrit, 6 min de vidéo,
24 min pour construire). Vous y indexez les 26 notes du fil rouge dans PostgreSQL,
vous les interrogez en SQL par les mots puis par le sens, et vous mesurez les
deux recherches avec le recall@5. Le support écrit (section 3 de `cours.md`)
donne les requêtes à connaître ; l'exercice 3 de `exercices.md` donne la mesure.

## Avant de commencer

Le guide d'installation (chapitre 00) est fait :

- la base pgvector tourne : `docker ps` affiche le conteneur `fyc-pgvector`
  (sinon, depuis le dossier `fyc-env` : `docker compose up -d`) ;
- Ollama répond, avec les deux modèles : `curl.exe http://localhost:11434/api/tags`
  liste `llama3.2:3b` et `embeddinggemma`. Il manque `embeddinggemma` ?
  `ollama pull embeddinggemma` (0,6 Go).

Toutes les commandes se lancent depuis ce dossier, dans PowerShell (Windows 11).
Sous bash, remplacez le `` ` `` de fin de ligne par `\` et `${PWD}` par `"$PWD"`.

## Dans ce dossier

- `notes/` : les 26 notes, au format du fil rouge (en-tête, puis Markdown). Le
  numéro qui préfixe le nom du fichier est l'identifiant de la note.
- `schema.sql` : les tables `projects`, `users`, `project_user`, `notes`, et les
  droits (Alice ne lit pas le projet Infra). Pas de recherche dedans.
- `charger-notes.php` : écrit `notes.sql`, l'insertion des 26 notes. Fourni.
- `indexer-squelette.php` : **à compléter** (trois étapes) ; écrit `embeddings.sql`.
- `indexer-corrige.php` : le corrigé, à ouvrir après avoir essayé.
- `vecteur-question.php` : vectorise une question, avec le même modèle. Fourni.
- `questions.php` : les cinq questions de référence et la question hors corpus,
  vectorisées ; écrit `questions.sql`. Fourni.
- `mesure-squelette.sql` : **à compléter** (le cœur des deux recherches) ;
  `mesure-corrige.sql` : le corrigé.
- `extraits-sdk-recherche.md` : le même travail avec le Laravel AI SDK et
  Spring AI (encart de 5 min, après la mesure).

## Étape 1 : les tables et les notes (5 min)

Chaque script PHP tourne dans un conteneur `php:8.5-cli` (Docker télécharge
l'image la première fois) : rien à installer. Il joint Ollama par
`host.docker.internal`, comme au contrôle 3 du guide.

```powershell
docker run --rm -v "${PWD}:/app" -w /app php:8.5-cli php charger-notes.php

docker cp schema.sql fyc-pgvector:/tmp/schema.sql
docker cp notes.sql fyc-pgvector:/tmp/notes.sql
docker exec fyc-pgvector psql -U noteflow -d noteflow -v ON_ERROR_STOP=1 -f /tmp/schema.sql
docker exec fyc-pgvector psql -U noteflow -d noteflow -v ON_ERROR_STOP=1 -f /tmp/notes.sql
```

Vérifiez : `docker exec fyc-pgvector psql -U noteflow -d noteflow -c "SELECT count(*) FROM notes"`
renvoie 26.

Pour rejouer l'étape depuis zéro : `docker exec fyc-pgvector psql -U noteflow -d noteflow -c "DROP SCHEMA public CASCADE; CREATE SCHEMA public;"`
(efface tout le contenu de la base de test).

## Étape 2 : chercher par les mots (3 min)

Dans la section 3.2 du support : ajoutez la colonne `tsv` et son index, puis
essayez la question entière et la requête « OU ». Pour lancer une requête :

```powershell
docker exec fyc-pgvector psql -U noteflow -d noteflow -c "SELECT count(*) FROM notes"
```

Pour un fichier de requêtes, copiez-le dans le conteneur avec `docker cp` puis
lancez `psql -f`, comme à l'étape 1.

## Étape 3 : indexer les notes (8 min)

1. Créez la table `note_embeddings` (section 3.3 du support).
2. Ouvrez `indexer-squelette.php` et écrivez les trois étapes : le texte à
   vectoriser, l'appel à Ollama, l'instruction SQL. Lancez-le :

   ```powershell
   docker run --rm --add-host=host.docker.internal:host-gateway `
     -e OLLAMA_URL=http://host.docker.internal:11434 `
     -v "${PWD}:/app" -w /app php:8.5-cli php indexer-squelette.php
   ```

   Il affiche `26 notes vectorisées avec embeddinggemma, écrites dans embeddings.sql`
   (une dizaine de secondes sur processeur). Tant qu'une étape manque, il dit
   laquelle et n'écrit rien.
3. Envoyez `embeddings.sql` à la base, comme à l'étape 1. Vérifiez :
   `SELECT count(*), min(vector_dims(embedding)) FROM note_embeddings` renvoie
   26 et 768.

Coincé ? Remplacez `indexer-squelette.php` par `indexer-corrige.php`.

## Étape 4 : chercher par le sens (4 min)

`vecteur-question.php` vectorise une question. Vous passez ensuite le vecteur à
`psql` dans une variable (`:'q'` dans la requête de la section 3.3) :

```powershell
$q = docker run --rm --add-host=host.docker.internal:host-gateway `
  -e OLLAMA_URL=http://host.docker.internal:11434 `
  -v "${PWD}:/app" -w /app php:8.5-cli php vecteur-question.php "Qu'a-t-on décidé pour la base de données ?"

docker cp ma-requete.sql fyc-pgvector:/tmp/ma-requete.sql
docker exec fyc-pgvector psql -U noteflow -d noteflow -v q="$q" -f /tmp/ma-requete.sql
```

Avec les droits (section 3.4), ajoutez `-v utilisateur=bruno`, puis `alice` :
Alice ne doit voir aucune note d'Infra.

## Étape 5 : mesurer (exercice 3)

La suite est dans `exercices.md`, exercice 3 : `php questions.php`, puis
`mesure-squelette.sql`.

## En cas de problème

- `Ollama ne répond pas` : Ollama n'est pas lancé, ou le conteneur ne le joint
  pas. Refaites le contrôle 3 du guide d'installation.
- `expected 768 dimensions, not N` : le vecteur n'a pas la taille de la colonne,
  donc le modèle n'est pas `embeddinggemma`.
- `relation "note_embeddings" does not exist` : l'étape 3.1 n'est pas faite.
- Le port : tout passe par `docker exec` sur le conteneur `fyc-pgvector`, donc
  `FORWARD_DB_PORT` n'intervient pas ici.
