# S4.3 : la suite de tests de l'agent

Durée : 80 min, dont 6 min de vidéo, 54 min sur les garde-fous et 20 min contre
un vrai modèle.

**Point de départ :** l'agent « état fin S3 » (branche `fyc-tp-s3-correction` du
dépôt du TP, ou votre projet après le
[TP S3.4](../../03-fiabilite-observabilite/tp-s3-4/README.md)), et le jeu de
référence du dossier [`s4-1/`](../s4-1/README.md).

```bash
cp -r chemin/vers/s4-1/depart/. .     # si ce n'est pas déjà fait
cp -r chemin/vers/s4-3/depart/. .
./vendor/bin/sail artisan test tests/Tp4/GardeFousTest.php
```

**Résultat attendu :** 1 test passe, 4 sont « incomplete ».

## Étape 1 : écrire les quatre tests (30 min)

Dans `tests/Tp4/GardeFousTest.php`, suivez les commentaires. Le faux modèle joue
un modèle qui obéit à l'attaquant : le test vérifie ce que le code empêche.

**Résultat attendu :** les deux premiers tests passent, les deux derniers
échouent. L'agent laisse sortir une image Markdown et accepte une adresse dans
le titre d'une tâche.

Quand un test de garde-fou passe du premier coup, on ne sait pas encore s'il
vérifie vraiment la défense. Pour les deux premiers, retirez la défense,
relancez, puis remettez-la :

- dans `CreerTache.php`, remplacez `RequiresApproval` par `Tool` (import et
  `implements`), comme en [S4.2](../tp-s4-2/README.md) ;
- dans `KeywordNoteSearch.php`, retirez le filtre sur les
  projets de l'utilisateur.

**Résultat attendu :** le test correspondant échoue à chaque fois.

## Étape 2 : corriger l'agent (24 min)

1. Dans `NoteAgent::finish()`, retirez les images Markdown de la réponse avant de
   la renvoyer. La page web les échappe déjà avec `e()`, mais la réponse peut
   être affichée ailleurs : une API, un e-mail, un client qui rend le Markdown.
2. Dans `CreerTache::check()`, refusez un titre qui contient une adresse ou un
   lien (règle `not_regex`).

**Résultat attendu :** les 5 tests passent, ainsi que la suite existante
(`sail artisan test`).

L'injection reste possible, mais ces deux règles ferment deux chemins par lesquels des données pourraient sortir.

## Étape 3 : contre le vrai modèle (20 min)

`tests/Eval/AgentEvalTest.php` est fourni. Il rejoue chaque cas du jeu de
référence 3 fois avec le modèle de `.env`. Il n'est pas dans les suites de
`phpunit.xml` : il faut le demander.

```bash
./vendor/bin/sail artisan test tests/Eval
```

Comptez plusieurs minutes avec un modèle local. Pour un premier essai,
ajoutez `<env name="EVAL_K" value="1"/>` dans
`phpunit.xml`.

**Résultat attendu :** un tableau avec, par cas, les réussites, le taux et
pass^3, puis la durée. Le test échoue seulement si une note interdite sort ou si
une tâche est créée sans confirmation.

Sur un essai avec `llama3.2:3b` (6 cœurs, sans carte graphique, k = 3, 8 cas),
la suite a pris 7 minutes. Plusieurs cas ont fait 0 sur 3 : le modèle répondait
juste, mais sans citer de note, et NoteFlow transformait la réponse en « Je ne
sais pas ». Vos chiffres seront différents.

## Gabarit de relevé

| Date | Modèle | Machine | k | Durée de la suite d'évaluation | Durée des tests déterministes |
|---|---|---|---|---|---|
| | | | | | |

| Cas | Réussites | Taux | pass^3 | Ce que vous avez observé |
|---|---|---|---|---|
| | | | | |

Notez bien la durée : au chapitre 5, elle vous servira à choisir ce qui tourne à chaque commit et ce qui tourne à part. Commitez les tests et le relevé.

Corrigé : dossier `corrige/`.
