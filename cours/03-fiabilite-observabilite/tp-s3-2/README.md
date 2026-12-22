# TP S3.2 : retry, coupe-circuit et repli

Durée : 23 min. Point de départ : la branche `fyc-tp-s2-correction` du dépôt
`fyc-tp`. La notion est expliquée dans [le support, section 2](../cours.md).

Vous écrivez trois décorateurs du port `ToolCallingPort`, puis le mode sans
IA. Aucun appel à un fournisseur n'est nécessaire : la doublure `PanneLlm`
répond les erreurs 429 et 503 à sa place.

## Préparation

Copiez le contenu de `depart/` à la racine de votre projet. Des fichiers
existants sont remplacés : commitez votre travail avant.

```bash
cp -r chemin/vers/tp-s3-2/depart/. .
./vendor/bin/sail artisan test tests/Tp3
```

**Résultat attendu** : des tests en échec, la plupart avec le message « reste
à écrire ». Ceux de `ErreursHttpTest` passent déjà.

Ce qui vous est fourni :

- `LlmCallFailed` porte le code HTTP, le `Retry-After` et un booléen
  `reessayable`. Les deux adaptateurs le remplissent.
- `PanneLlm`, la doublure : `PanneLlm::suite([429, 503])` échoue deux fois puis
  répond, `PanneLlm::toujours(503)` échoue à chaque appel.
- `AgentServiceProvider` monte les décorateurs, `config/resilience.php` les
  règle.

## Étape 1 : RetryLlm (7 min)

Dans `app/Infrastructure/Llm/RetryLlm.php`, écrivez `next()` et `attente()`.

```bash
./vendor/bin/sail artisan test --filter=RetryLlmTest
```

**Résultat attendu** : 5 tests passent. Les attentes sont simulées par
`Sleep::fake()`, le test ne dort pas.

## Étape 2 : CoupeCircuit (8 min)

Écrivez `autorise()`, `succes()` et `echec()`. L'état va dans le cache.

```bash
./vendor/bin/sail artisan test --filter=CoupeCircuitTest
```

**Résultat attendu** : 4 tests passent, en quelques secondes (la pause est
réellement attendue).

## Étape 3 : RepliLlm (5 min)

Essayez les niveaux dans l'ordre, en sautant ceux dont le circuit est ouvert.

```bash
./vendor/bin/sail artisan test --filter=RepliLlmTest
```

**Résultat attendu** : 2 tests passent. Le premier vérifie que le fournisseur
en panne reçoit 9 appels pour 5 requêtes, puis plus aucun.

## Étape 4 : le mode sans IA (3 min)

Dans `AgentController::ask()`, ajoutez les notes trouvées par la recherche à la
redirection. La vue est fournie.

```bash
./vendor/bin/sail artisan test tests/Tp3
```

**Résultat attendu** : tous les tests passent.

## Voir la panne dans le navigateur

Ajoutez `LLM_PANNE=503` dans `.env`, ouvrez http://localhost/agent et posez la
question « PostgreSQL ».

**Résultat attendu** : avec `LLM_PROVIDER=ollama`, le message « L'IA est
indisponible » et la liste des notes trouvées. Avec `LLM_PROVIDER=http`, le
modèle local répond à la place du fournisseur en ligne, si Ollama est lancé.

Retirez la ligne `LLM_PANNE` ensuite.

## Corrigé

Le dossier `corrige/` contient les quatre fichiers remplis. Deux choix à
comparer avec les vôtres :

- Un `Retry-After` de plus de 10 s n'est pas attendu : l'exception remonte
  aussitôt au repli.
- `RepliLlm` signale au circuit tous les échecs, y compris ceux qu'on ne
  réessaie pas (une clé refusée échouera aussi à l'appel suivant).

Pour comparer avec les SDK et Resilience4j :
[extraits](../s3-2/extraits-sdk-resilience.md).
