# La même recherche, avec et sans SDK

Encart de la séquence S2.3 (5 min de lecture). Vous venez d'indexer 26 notes et
de les interroger en SQL. Voici la même chose avec le Laravel AI SDK et avec
Spring AI. Le but n'est pas de choisir : c'est de repérer ce que le SDK écrit à
votre place, et ce qui reste à votre charge.

Les extraits sont adaptés de la documentation et **ne sont pas exécutés**. Les
noms `Note`, `readableProjectIds()` et `project` sont ceux de NoteFlow, pas
ceux de la documentation. Pages lues le 30 novembre 2026 : Laravel 13.x
(_AI SDK_ et _Queries_), Spring AI (_Vector Databases_ et _PGvector_).

## 1. Notre version, sans SDK

Dans ce dossier : `indexer-corrige.php` (un appel à `/api/embed`, une ligne
`INSERT` par note) et les requêtes SQL du support (`ORDER BY embedding <=> …
LIMIT 5`, droits dans le `WHERE`).

Cinq choses sont écrites par vous : le texte vectorisé, la dimension de la
colonne, le nom du modèle gardé avec chaque vecteur, le filtre des droits, la
requête de recherche.

## 2. Avec Laravel 13 et le Laravel AI SDK

**Vectoriser.** `Embeddings::for([...])->generate()` renvoie un vecteur par
texte, dans `$response->embeddings` :

```php
use Laravel\Ai\Embeddings;

$response = Embeddings::for([$note->title."\n\n".$note->content])->generate();
```

**Chercher.** `whereVectorSimilarTo` filtre par similarité cosinus et trie, plus
similaire d'abord. `minSimilarity` va de 0.0 à 1.0, où 1.0 est identique. Avec
une chaîne à la place du vecteur, Laravel vectorise la question lui-même :

```php
$notes = Note::query()
    ->whereIn('project_id', $user->readableProjectIds())
    ->whereVectorSimilarTo('embedding', 'Qu\'a-t-on décidé pour la base de données ?')
    ->limit(5)
    ->get();
```

**Donner la recherche à un agent.** L'outil `SimilaritySearch` expose la même
recherche, avec un seuil, une limite et une fonction pour restreindre la
requête. C'est cette fonction qui porte les droits :

```php
SimilaritySearch::usingModel(
    model: Note::class,
    column: 'embedding',
    minSimilarity: 0.7,
    limit: 5,
    query: fn ($query) => $query->whereIn('project_id', $user->readableProjectIds()),
),
```

Ce que le SDK écrit à votre place : l'appel au fournisseur d'embeddings, le
`ORDER BY` par distance, la conversion distance en similarité. Ce qui reste à
vous : la colonne `vector(768)` et son modèle, la liste des projets lisibles, le
seuil (le `0.7` ci-dessus est celui de la documentation, pas une valeur à
copier : voir 3.6 du support), la mesure du recall@5.

## 3. Avec Spring AI

**Indexer.** Un `VectorStore` reçoit des `Document` : un texte et des métadonnées.
Il appelle lui-même le modèle d'embeddings configuré :

```java
Document document = new Document(note.getContent(), Map.of("project", "Infra"));
vectorStore.add(List.of(document));
```

**Chercher.** `SearchRequest` porte la question, le nombre de résultats
(`topK`, 4 par défaut), le seuil (`similarityThreshold`, entre 0 et 1, 0 par
défaut donc tout accepter) et un filtre sur les métadonnées :

```java
List<Document> notes = vectorStore.similaritySearch(SearchRequest.builder()
    .query("Qu'a-t-on décidé pour la base de données ?")
    .topK(5)
    .filterExpression("project in ['Produit', 'Équipe']")
    .build());
```

Les droits passent ici par une métadonnée écrite à l'indexation (`project`),
puis par un filtre à chaque recherche. La liste des projets lisibles par
l'utilisateur reste à calculer par votre code. Autre différence avec notre
version : le magasin PGvector de Spring AI crée par défaut un index **HNSW**
(approximatif), alors que nous avons cherché en exact sans index. La
documentation de PGvector le précise, et le support (3.7) explique ce que cela
change pour le recall.

## 4. Ce qu'il faut en retenir

- Le SDK raccourcit l'appel, pas la décision : dimension, modèle, droits, seuil
  et mesure restent à votre charge.
- Sans avoir écrit la requête une fois, on ne voit pas ce que le SDK cache. C'est
  pour cela que S2.3 la fait écrire à la main.
