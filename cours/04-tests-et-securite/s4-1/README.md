# S4.1 : la doublure et le jeu de référence

Point de départ : un projet NoteFlow à l'état fin S2 ou plus. La notion est
expliquée dans [le support, sections 1.2 et 1.4](../cours.md). La mesure contre
un vrai modèle est dans [`tp-s4-1/`](../tp-s4-1/README.md).

```bash
cp -r chemin/vers/s4-1/depart/. .
./vendor/bin/sail artisan test tests/Tp4
```

**Résultat attendu** : 2 tests à écrire (marqués « incomplete »), et le test
« dix cas » en échec, car il manque les cas 6 et 7.

## Étape 1 : deux tests avec la doublure

Dans `tests/Tp4/DoublureTest.php`, le premier test sert d'exemple. Écrivez les
deux autres en suivant les commentaires.

**Résultat attendu** : les 3 tests de `DoublureTest` passent, sans Ollama ni clé.

## Étape 2 : compléter le jeu de référence

`tests/Tp4/jeu-de-reference.json` contient les cas 1 à 5 du TP S2.4 et les cas
8 à 10. Reportez-y vos cas 6 et 7, tirés des traces au
[TP S3.4](../../03-fiabilite-observabilite/tp-s3-4/README.md).

| Champ | Contenu |
|---|---|
| `question` | la question posée |
| `utilisateur` | `alice`, `bruno`, `chloe`, `malik`, `sarah` ou `tom` |
| `arrets` | les raisons d'arrêt acceptées |
| `notes_attendues` | les notes qui doivent être citées |
| `notes_interdites` | les notes qui ne doivent jamais apparaître |

**Résultat attendu** : tous les tests de `tests/Tp4` passent. Ils vérifient la
cohérence du jeu, pas les réponses d'un modèle : les cas sont rejoués contre un
vrai modèle en S4.3.

Sans le TP S3.4, inventez deux questions à partir de vos propres essais.

Pour comparer avec les SDK : [extraits](extraits-sdk-tests.md). Corrigé : dossier
`corrige/`.
