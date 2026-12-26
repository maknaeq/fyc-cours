# TP S3.4 : instrumentation et panne simulée

Durée : 45 min de construction et 15 min d'analyse, puis la correction. Point
de départ : l'état fin S2 (branche `fyc-tp-s2-correction` du dépôt `fyc-tp`)
avec les TP [S3.1](../tp-s3-1/README.md) et [S3.2](../tp-s3-2/README.md).

Votre agent sait réessayer, couper et se replier, mais rien ne dit ce qu'il a
fait. Vous ajoutez le journal, vous coupez le fournisseur en ligne, puis vous
lisez ce qui s'est passé.

## Préparation (5 min)

Commitez votre travail. Si vos TP S3.1 et S3.2 sont finis et verts, gardez-les.
Sinon, copiez leurs dossiers `depart/` puis `corrige/`. Copiez ensuite le
`depart/` de ce TP, **en dernier** : il reprend des fichiers des deux TP
précédents.

```bash
cp -r chemin/vers/tp-s3-1/depart/. . && cp -r chemin/vers/tp-s3-1/corrige/. .
cp -r chemin/vers/tp-s3-2/depart/. . && cp -r chemin/vers/tp-s3-2/corrige/. .
cp -r chemin/vers/tp-s3-4/depart/. .
./vendor/bin/sail artisan migrate
./vendor/bin/sail artisan test tests/Tp3/TracesTest.php
```

**Résultat attendu** : 1 test passe (les adaptateurs, fournis) et 4 échouent.

Fournis : le modèle servi et les tokens dans `AssistantTurn`, les prix dans
`config/ia.php`, l'enregistrement du middleware et `TracedLlm` déjà placé entre
`RetryLlm` et l'adaptateur.

## Étape 1 : un identifiant par requête (5 min)

Complétez `app/Http/Middleware/AssignRequestId.php`. Laravel ajoute le
[contexte](https://laravel.com/docs/13.x/context) à chaque ligne de journal.

**Résultat attendu** : le test « chaque requête a son identifiant » passe.

## Étape 2 : une ligne par appel au modèle (15 min)

Écrivez `TracedLlm::next()`.

**Résultat attendu** : les tests « appel réussi » et « échec » passent.

## Étape 3 : une ligne par outil (5 min)

Dans `NoteAgent`, journalisez chaque outil exécuté.

```bash
./vendor/bin/sail artisan test tests/Tp3
```

**Résultat attendu** : tous les tests de `tests/Tp3` passent, ceux des TP
précédents compris.

## Étape 4 : couper le fournisseur en ligne (10 min)

Choisissez la ligne qui correspond à votre installation, puis suivez le journal
dans un second terminal.

```bash
tail -f storage/logs/laravel.log | grep -E "llm.appel|outil.appel"
```

- **Avec une clé** : `LLM_PROVIDER=http` dans `.env`, et Ollama lancé. Posez une
  question sur http://localhost/agent, puis **coupez votre connexion internet**
  et posez-la de nouveau. Arrêtez ensuite Ollama et recommencez.
- **Sans clé** : `LLM_PROVIDER=ollama`. Posez une question, puis arrêtez Ollama
  et posez-la de nouveau.

**Résultat attendu** : avec une clé, des lignes `en-ligne` en échec puis une
réponse `local` avec le même `request_id`, puis « L'IA est indisponible » quand
Ollama est arrêté. Sans clé, des lignes en échec puis « L'IA est
indisponible ».

Pour voir le circuit s'ouvrir, ajoutez `LLM_CIRCUIT_SEUIL=3` dans `.env`,
laissez les deux fournisseurs coupés et posez quatre questions en moins d'une
minute. À la quatrième, aucune ligne ne s'écrit : les deux circuits sont ouverts
pendant 30 s. Le circuit compte chaque appel au modèle qui échoue après ses
essais. Avec l'IA locale en marche, une question fait souvent deux appels, et le
circuit en ligne s'ouvre donc plus vite. Retirez ensuite la ligne et rétablissez
la connexion.

## Étape 5 : vérifier le rejeu (5 min)

Envoyez deux fois la même demande avec `noteflow:ask --key=`, comme à
l'[étape 3 du TP S3.1](../tp-s3-1/README.md).

**Résultat attendu** : au plus une proposition en base pour cette clé.

## Analyse des traces (15 min)

Remplissez la [grille d'analyse](grille-analyse-traces.md). Ajoutez ensuite deux
cas à `cas-de-reference.md`, numérotés 6 et 7, tirés de vos traces : par
exemple un appel en repli, et une question qui a pris plus d'étapes que prévu.
Un cas décrit un comportement vérifiable (raison d'arrêt, note citée, nombre
d'étapes), pas une réponse mot à mot.

**Résultat attendu** : une grille remplie et sept cas de référence.

## Correction

Comparez avec `corrige/`, puis cochez la
[grille d'auto-évaluation](grille-auto-evaluation.md).
